class_name BossGanon2
extends GameObj
## Ganon2 — the advancing wall-body of Dragmire Tower (_PalcH_20, tile
## PalcH_032). W6 Ganon endgame Phase 3 (notes/unported_mechanics/
## RESEARCH_GANON_FORMS.md §4). Sources: Ganon2_init1/init2/update/
## update_battle(+_1/_2/_3/_4/_5/_6a)/udp/draw, Ganon_init_1, update_EF11,
## SpikeBall1_init_1/update/udp/init3, init_Flame2/update_Flame2/usd_Flame2,
## init_Rock1/update_Rock1, draw_skull_1a, aud_play_combo1
## (ZALiA-src/scripts, re-verified against extracted/code).
##
## The GM shape, kept exactly:
##  - NO ArenaGates, NO camera pin, NO boss HP bar: Boss_init_2.gml excludes
##    ancestor Ganon (obj 36) from gate creation; Ganon2_update_battle.gml:8
##    has `//if (hp) Boss_HPBar_udp();` commented out. The director here only
##    records the init2:61-64 arena override (arena_xl = -PAGE_CLMS = -32,
##    arena_xr = rm_w + 64) — nothing downstream reads it.
##  - Trigger = ROOM ENTRY (no summon, no proximity arm): RM_ENTER waits for
##    the PC to be grounded after the pit drop (Ganon2_update.gml:10-27), then
##    INTRO1 = 192f stare-down (:25), INTRO2 = screenshake + he steps left
##    1px every 4 frames from off the right edge until x <= StartBattle_X =
##    (rm_w - $50) + ww_ (:53-84, init1:192) -> locks clear,
##    Boss_play_battle_music() -> BATTLE. Theme "_Ganon2" with NO intro track
##    (Ganon2_init1.gml:22-26: `MusicBattle_INTRO = 0`).
##  - hp = 9 HARD-CODED (Ganon2_init1.gml:85-86; the data-row hp_idx is
##    overridden). Death is fully scripted: DONE ends with `state = 0`
##    (Ganon2_update.gml:461-468) — a silent despawn that never runs the XP
##    payout path, so the dl_XP[32] = 1000 row (GameObjectData_Create:876 +
##    init_data_xp) is NEVER PAID. xp_award stays 0 here to match.
##  - The advance: per-frame sub-px add = round(32 + 40*(HP-hp)/HP), clamped
##    32..72 (update_battle:18-25); the accumulator moves him 1px left per
##    256 sub-px and each px step EATS any wall tiles overlapping his left
##    edge (probed every 8px of his height at (xl+1, yt+4+i*8),
##    update_battle:27-67), popping embedded SpStA stab-blocks
##    (`with(SpStA) behavior = BVR_STBD`, :48-56).
##  - The crystal: home slot on the brow + 3 firing slots (dg_Positions,
##    init1:110-134); fade machine 0 opaque / 2 fade-out / 1 fade-in
##    (update_battle:91-138); slot projectiles SpikeBall1 ver 2 / Flame2 /
##    Rock1 with the exact GM speed bytes (:149-214); 4x6 hurtbox at
##    (Crystal_X-2, Crystal_Y-3), stand/crouch stab bits only, one hit per
##    swing latch (cs & CS_SW1 = $20) — 9 hits kill (:218-274).
##  - Crush: PC sensor box pinned between the body and a solid to his left =
##    get_stat_max("_Heart") damage (halved when not at the actual left wall,
##    :280-309). NOTE (research-doc correction): PC_take_damage.gml:4 exits on
##    iframes_timer for ALL callers, so the ":298 `_X < LEFT_WALL_XR ||`"
##    branch never actually bypasses iframes — the effective rule is
##    "no crush while iframes run", which the port's take_damage_from gate
##    reproduces.
##  - Death ceremony (Ganon2_update.gml:118-286): crystal explosions ->
##    combo1($C) + body explosion shower (cues EXPLOSION_DUR1/2/3, flash at
##    g.BOSS_DEATH_FLASH_CUE = 104) -> body flickers out -> the SLIME falls
##    out (gravity 2), the crystal drops onto its forehead (Crystal_YOFF1 =
##    -5), a _Cast_Spell + skull-tease flicker (draw_skull_1a preset 1), then
##    it hops off-screen right (Ganon2_update_6a: 1-in-8 hop, hspd
##    max(32±rand4, pc.HSPD_MAX1+8), vspd $E8±rand4) -> pc_lock 0, DONE,
##    state = 0.
##
## Quest keys (GM string builds; rm 20's 3rd data_spawn = PRIO02,
## rm_data_init_Palc_H.gml "20" block):
##  - "_Has_Reached_Ganon2" (Ganon2_init1.gml:199)
##  - Defeated: "_File_Quest01_Defeated__PalcH_20_PRIO02" (init2:75; written
##    at hp 0, update_battle:246)
##  - Fought: "_PalcH_20_PRIO02_Battle_Count_Quest01" (init2:76,96)
##  - "Ganon3_Phase02" RESET to 0 when a fight starts (init2:98) — the room-21
##    cameo (W7) sets it when the slime exits right (Ganon3_update.gml:38-52).
##
## The explosion puffs hold real dl_goc1 slots but are drawn by the boss.

const WW := 128                 # spr_Ganon_Form2_1a 128x176 (meta/sprites.json)
const HH := 176
const SLIME_W_ := 24            # spr_Slime_Body1_Large1a 48x32 halves
const SLIME_H_ := 16            #   (Ganon_init_1.gml:14-15)
const HP := 9                   # Ganon2_init1.gml:85
const ATK := 8                  # data_go_prop2 atk 8 (combat.json; runtime-unused
								#  — the crush passes ALT damage, see _crush)
const VSPD_GRAV_C := 2          # Ganon2_init1.gml:69

# durations (Ganon2_init1.gml:73-82)
const DUR1 := 0x28              # crystal fade-out arm
const DUR2 := 0x28              # fade-out after a hit
const DUR4 := 0x40              # home dwell / fade-in
const DUR5 := 0xFF              # firing-slot dwell base
const DUR7 := 0x10              # slot-arrival vulnerability grace
const DUR9 := 0x80              # rm-enter screenshake delay (min $10 refought)
const FADE_TIMING := 0x04       # blink gate g.counter1 & 4

const ADV_MIN := 0x20           # update_battle:20
const ADV_MAX := 0x48           # update_battle:21
const STUN_DURATION1 := 48      # init_vars_go_2a.gml:2

# death ceremony (Ganon2_init1.gml:159-170 + g_Create.gml:1948)
const EXPLOSION_DUR1 := 0x90    # 144
const EXPLOSION_DUR2 := 0xA0    # 160 (DUR1+$10)
const EXPLOSION_DUR3 := 0x50    # 80
const EXPLOSION_CUE2 := 0x78    # 120 (DUR1-$18)
const EXPLOSION_CUE6 := 0x30    # 48
const EXPLOSION_CUE7 := 0x48    # 72 (CUE6+$18)
const FLASH_CUE := 104          # g.BOSS_DEATH_FLASH_CUE
const FORM3_DUR1 := 0x40        # landing jiggle (init1:104)
const FORM3_DUR2 := 0x20        # skull-tease window (init1:105)
const CRYSTAL_TERM_VEL := 0x50  # init1:146 ($5<<4)
const CRYSTAL_TIMING1 := 0x4    # init1:148 (death blink gate)
const CRYSTAL_YOFF1 := -5       # init2:32 (forehead perch)

## dg_Positions (Ganon2_init1.gml:110-134), offsets from the body CENTRE:
## pos0 brow slot (0, -(($5<<3)+$4)) = (0,-44); pos1 (-(ww_)+4, -(hh_)+($3<<3)+8)
## = (-60,-56) -> SpikeBall1 ver 2; pos2 = pos1.y + ($9<<3) = (-60,16) ->
## Flame2; pos3 = pos2.y + ($6<<3) = (-60,64) -> Rock1.
const SLOT_OFF: Array[Vector2i] = [Vector2i(0, -44), Vector2i(-60, -56),
	Vector2i(-60, 16), Vector2i(-60, 64)]
const SLOT_PROJ := ["", "energyball", "flame2v1", "rock1"]

## Ganon2_init1.gml:144 PC_LOCK = 16777211: PC_LOCK_ALL with bit 4 (vertical
## update) clear, so the PC still falls in during RM_ENTER
const PC_LOCK_RM := 16777211
const QUEST_REACHED := "_Has_Reached_Ganon2"    # Ganon2_init1.gml:199
## Per-quest datakeys (Ganon pattern, Ganon1_init1.gml:4-5) — threaded (#198).
static func quest_defeated_key() -> String:
	return "_File_Quest%02X_Defeated__PalcH_20_PRIO02" % SaveGame.quest_num
static func quest_fought_key() -> String:
	return "_PalcH_20_PRIO02_Battle_Count_Quest%02X" % SaveGame.quest_num
const QUEST_PHASE02 := "Ganon3_Phase02"         # Ganon2_init2.gml:98 (reset)

# GM sub_state enum, ordinals exact (Ganon2_init1.gml:29-46)
enum SS { RM_ENTER = 1, DIALOGUE1, INTRO1, INTRO2, INTRO3, BATTLE,
	POST_BATTLE1, POST_BATTLE2, POST_BATTLE3, EXPLODE_BODY, NF_FALL,
	NF_LEAVE1, NF_LEAVE2, NF_LEAVE, DIALOGUE2, DONE }
# (The BattleState enum at init1:48-58 is DECLARED but the battle runs on the
#  crystal's own fade machine — the enum is unused in GM; not ported.)

var sub_state: int = SS.RM_ENTER
var timer := 4                  # sub-state gate (Ganon2_init2.gml:26)
var timer1 := 0
var timer2 := 0
var crystal_timer := 0
var dur9 := DUR9                # refought: min($10, DUR9>>3) (init2:90)
var ww := WW                    # draw_gm anchor reads these
var hh := HH
var _grav := 0                  # GM vspd_grav (post-add, updateY.gml:37)

# advance accumulator (update_battle:18-31; GM reuses `hspd` as the addend)
var adv_rate := 0               # per-frame sub-px add (probe-visible)
var adv_sub := 0                # GM hspd_sub

# crystal state block (Ganon_init_1.gml:29-51 + Ganon2_init1.gml:137-149)
var crystal_position := 0       # 0 home, 1..3 firing slots
var crystal_fade_state := 0     # 0 opaque, 1 fade-in, 2 fade-out
var crystal_sprite_state := 3   # 1 empty/blue, 2 red, 3 red strobing (init1:138)
var crystal_can_draw := true
var crystal_detached := false
var crystal_x := 0              # world centre (used once detached)
var crystal_y := 0
var crystal_vspd := 0
var aura_idx := 0               # CrystalAura_pi - PI_MOB_ORG (Ganon2_udp.gml:8-14)

# Form3 slime hand-off (Ganon2_init1.gml:90-106)
var form3_can_draw := false
var form3_sprite_idx := 0       # 0 solid set (Large1a/1b), 1 transparent set (2a/2b)

var can_draw_self := true
var ground_y_gm := 0            # GROUND_Y (init2:16 down-scan)
var start_battle_cx := 0        # StartBattle_X (init1:192, a CENTRE x)
var left_wall_xr := 0           # init2:20-22 (crush full-damage boundary)
var dead := false               # never set; group protocol only

var director := BossDirector.new()
var _puffs: Array = []          # [cx, cy, ttl, slot] BossExplosion stand-ins; each
                                # holds a real dl_goc1 slot (Projectile.claim_slot)
var _anchored := false

## Set at dispatch from the scene root's "bgr1_material" meta (the slime's
## pale PI_BGR1 palette, Ganon2_draw.gml:52).
var _mat_bgr1: Material = null

static var _tex := {}
var _fx_under: GanonUnderFx = null
var _fx_over: GanonOverFx = null


## Under-layer child (z -1): skull tease -> detached crystal -> slime — GM
## draws these BEFORE the body (Ganon2_draw.gml:8-58).
class GanonUnderFx extends Node2D:
	var b: BossGanon2
	func _draw() -> void:
		if b != null:
			b._draw_under(self)


## Over-layer child (z +1): attached crystal + aura + explosion puffs — GM
## draws these AFTER the body (Ganon2_draw.gml:77-93).
class GanonOverFx extends Node2D:
	var b: BossGanon2
	func _draw() -> void:
		if b != null:
			b._draw_over(self)


func _init() -> void:
	set_vitals(HP, 0)            # hp 9 hard-coded (init1:85); XP NEVER PAID
								 # (state=0 silent despawn, update:461-468;
								 #  dl_XP[32]=1000 documented above)
	is_boss = true
	if _tex.is_empty():
		_load_textures()


func _load_textures() -> void:
	# body + face + brow slot draw under the body's own PI_MOB_RED material
	# (set_combat pal "RED" = data_go_prop2 PIb; Ganon2_draw.gml:64-73
	# pal_swap_set(palidx) wraps all three).
	_tex["body"] = _ld("res://assets/enemies/spr_Ganon_Form2_1a_0.png")
	_tex["face"] = _ld("res://assets/enemies/spr_Ganon_Form2_Face1a_0.png")
	_tex["slot"] = _ld("res://assets/enemies/spr_Stone_Crystal_Slot_1a_0.png")
	# crystal (Ganon2_udp.gml:17-30) and its aura
	_tex["cr_b"] = _ld("res://assets/enemies/spr_Crystal_1b_0.png")
	_tex["cr_a"] = _ld("res://assets/enemies/spr_Crystal_1a_0.png")
	_tex["aura"] = _ld("res://assets/enemies/spr_Aura_2a_WRB_0.png")
	# slime sets (Ganon2_init1.gml:90-98): col 0 = Large1a reg / Large1b
	# squished; col 1 = Large2a/2b (the transparent tease set). Shine rows are
	# never drawn by Ganon2_draw (Ganon3 uses them — W7).
	_tex["sl_0_0"] = _ld("res://assets/enemies/spr_Slime_Body1_Large1a_0.png")
	_tex["sl_0_1"] = _ld("res://assets/enemies/spr_Slime_Body1_Large1b_0.png")
	_tex["sl_1_0"] = _ld("res://assets/enemies/spr_Slime_Body1_Large2a_0.png")
	_tex["sl_1_1"] = _ld("res://assets/enemies/spr_Slime_Body1_Large2b_0.png")
	# skull tease = draw_skull_1a preset 1 (Ganon2_draw.gml:11): Mouth2a at
	# y+1, Horns/Main/Nose/Eyes1a/Pupils2a at y+0, all PI_MOB_RED
	# (draw_skull_1a.gml preset table + :125-131). Literal paths — the sprite
	# extractor scans .gd source for res:// literals.
	var skull_paths := {
		"sk_Mouth2a": "res://assets/enemies/spr_GanonSkull_Mouth2a_0.png",
		"sk_Horns1a": "res://assets/enemies/spr_GanonSkull_Horns1a_0.png",
		"sk_Main1a": "res://assets/enemies/spr_GanonSkull_Main1a_0.png",
		"sk_Nose1a": "res://assets/enemies/spr_GanonSkull_Nose1a_0.png",
		"sk_Eyes1a": "res://assets/enemies/spr_GanonSkull_Eyes1a_0.png",
		"sk_Pupils2a": "res://assets/enemies/spr_GanonSkull_Pupils2a_0.png",
	}
	for k in skull_paths:
		_tex[k] = _ld(skull_paths[k])
	# explosion puffs (init_BossExplosion: PI_MOB_ORG; SPR1 small / SPR2 big)
	_tex["ex_a"] = _ld("res://assets/enemies/spr_Explosion1A_0.png")
	_tex["ex_b"] = _ld("res://assets/enemies/spr_Explosion1B_0.png")


## Picture `n` in one of the room's enemy palettes.
static func _mob_tex(n: String, idx: String) -> Texture2D:
	var t: Texture2D = _tex.get(n)
	return Palette.baked_mob_texture(t.resource_path, idx) if t != null else null


static func _ld(p: String) -> Texture2D:
	return load(p) if ResourceLoader.exists(p) else null


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)
	add_to_solid_insts(1)
	_place_box()


func _place_box() -> void:                      # update_body_hb_1a, row 97
	solid_box = Rect2i(xl, yt, WW, HH)


func _ready() -> void:
	# Ganon2_init2.gml:19-23: the energy balls' colours take over the purple palette
	Palette.change_room_mob("PUR", ["#FCFCFC", "#FC9838", "#FCD8A8", "#010101"])
	if _fx_under == null:
		_fx_under = GanonUnderFx.new()
		_fx_under.b = self
		_fx_under.z_index = -1
		add_child(_fx_under)
		_fx_over = GanonOverFx.new()
		_fx_over.b = self
		_fx_over.z_index = 1
		add_child(_fx_over)
	# audio_group_stop_all(mus) + can_play gates (Ganon2_init2.gml:53-55);
	# rooms 32/33/34 author mus1 = 0 anyway (rm_data_init_Palc_H "20" block)
	var mn := get_parent()
	if mn != null and "music_player" in mn:
		mn.music_player.stop()
		mn._music_theme = ""


# ----------------------------------------------------------------- geometry

## get_ground_y.gml over this boss's solid grid (GameObj.get_ground_y: the
## start-in-solid latch, clamped _DEFAULT, _SOLID_BITS 1).
func _get_ground_y(px: int, py: int, dir: int, dflt: int) -> int:
	return GameObj.get_ground_y(solid, solid_w, solid_h, px, py, dir, dflt)


## Ganon2_init2 (init2:8-99): GROUND_Y = get_ground_y(rm_w_, (rm_row0<<3)+128,
## 1, (rm_row0+27)<<3) — rm_row0 = rm_rows - 32 (g_Room_Start.gml:333), so 32
## in the 64-row _PalcH_20; spawn OFF the right edge on the ground (set_xy
## centre = (rm_w+8+ww_, GROUND_Y-hh_) -> top-left (rm_w+8, GROUND_Y-176)); the
## LEFT_WALL_XR single-cell probes; arena override; quests + re-fight routes.
func anchor_spawn() -> void:
	_anchored = true
	var rm_w := solid_w << 3
	var rm_h := solid_h << 3
	director.gates_enabled = false           # obj 36: never gated (Boss_init_2)
	# arena override (init2:61-64): recorded verbatim, unused downstream
	director.arena_xl = -32                  # -PAGE_CLMS (PAGE_W>>3, GMX consts)
	director.arena_xr = rm_w + 64
	director.arena_w = director.arena_xr - director.arena_xl
	director.arena_x = director.arena_xl + (director.arena_w >> 1)
	var rm_row0 := solid_h - 32                         # g_Room_Start.gml:333
	ground_y_gm = _get_ground_y(rm_w >> 1, (rm_row0 << 3) + 128, 1,
		(rm_row0 + 27) << 3)                            # init2:8
	xl = rm_w + 8                                       # init2:9 set_xy
	yt = ground_y_gm - HH
	# LEFT_WALL_XR (init2:10-12): find_row_solid(0, 32, rm_row0, 1, -1,
	# rm_row0+5) + 1, then find_clm_solid(0, 0, _ROW, 1, -1, 5); limit -1 =
	# ONE cell each (find_rc_solid.gml:16 min(abs(-1),255)); bits 0 = the
	# non-solid search; XR = _CLM<<3.
	var row := TileWorld.find_row_solid(solid, solid_w, solid_h, 0, 32, rm_row0,
		1, -1, rm_row0 + 5) + 1
	var clm := TileWorld.find_clm_solid(solid, solid_w, solid_h, 0, 0, row,
		1, -1, 5)
	left_wall_xr = clm << 3
	start_battle_cx = (rm_w - (0xA << 3)) + (WW >> 1)   # init1:192
	crystal_x = xl + (WW >> 1) + SLOT_OFF[0].x          # init2:29-30
	crystal_y = yt + (HH >> 1) + SLOT_OFF[0].y
	SaveGame.set_quest(QUEST_REACHED)                   # init1:199
	timer = 4                                           # init2:26
	if SaveGame.has_quest(quest_defeated_key()):        # init2:78-84
		xl = -(WW << 1) - (WW >> 1)                     # set_xy(-(ww<<1), rm_h+hh)
		yt = rm_h + (HH >> 1)
		timer = 0
		sub_state = SS.DONE
	else:
		if SaveGame.has_quest(quest_fought_key()):      # init2:87-94
			xl = start_battle_cx - (WW >> 1)            # set_xy(StartBattle_X, y)
			dur9 = mini(0x10, DUR9 >> 3)
			timer = 4
		SaveGame.set_quest(quest_fought_key())          # init2:96 (count -> set)
		SaveGame.quests.erase(QUEST_PHASE02)            # init2:98 (reset to 0)
	position = Vector2(xl, yt)


# ------------------------------------------------------------------ helpers

func _cx() -> int:
	return xl + (WW >> 1)


func _cy() -> int:
	return yt + (HH >> 1)


## GM updateY (updateY.gml): 4.4 step then vspd += vspd_grav (POST-add) with
## the anti-spring clamp — same helper the W5 Moai uses.
func _update_y() -> void:
	if vspd == 0:
		vspd = (vspd + _grav) & 255
		return
	var prev := vspd
	step_y_44()
	vspd = (vspd + _grav) & 255
	if _grav > 0 and prev < 0x80:
		vspd = clampi(vspd, 0x00, 0x7F)


## rectInView.gml = rectInRect(a, viewXL, viewYT, viewW, viewH) — strict
## overlap with the GM view (GmView.rect_in_view).
func _rect_in_view(_player: Player, rx: int, ry: int, rw: int, rh: int) -> bool:
	return GmView.rect_in_view(rx, ry, rw, rh)


func _stop_all_music() -> void:
	var mn := get_parent()
	if mn != null and "music_player" in mn:
		mn.music_player.stop()
		mn._music_theme = ""


func _despawn_all_goc() -> void:
	if not is_inside_tree():
		return
	for n in get_tree().get_nodes_in_group("goc"):
		n.queue_free()


## aud_play_combo1 rows (aud_play_combo1.gml):
func _combo1_7() -> void:      # $07: _BridgeCrumble + _BlockBreak
	GameAudio.play("_BridgeCrumble", self)
	GameAudio.play("_BlockBreak", self)


func _combo1_b() -> void:      # $0B: _StrikeEnemy + _EnemyDeath
	GameAudio.play("_StrikeEnemy", self)
	GameAudio.play("_EnemyDeath", self)


func _combo1_c() -> void:      # $0C: $0B + _Open_LockedDoor
	_combo1_b()
	GameAudio.play("_Open_LockedDoor", self)


## GM tile_change_1a(depth, x, y, 0, 0, 0): art erased on the FGWALL/BREAK
## layer + solid 0 (update_battle:44-46). TileWorld's erase sweep clears the
## cell from every layer; probes drive the shared grid directly.
func _tile_clear(px: int, py: int) -> void:
	var cx := px >> 3
	var cy := py >> 3
	if not solid.is_empty() and cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
		solid[cy * solid_w + cx] = 0
	var mn := get_parent()
	if mn != null and "world" in mn and mn.world is TileWorld:
		mn.world._erase_original_cell(cx, cy)
		mn.world._erase_runtime_cell(cx, cy)


## `with(SpStA) if (!behavior && rectInRect(cell,1,1, block 16x16)) behavior =
## BVR_STBD` (update_battle:48-56): an eaten tile pops the embedded stab-block.
func _pop_stab_statues(tx: int, ty: int, player: Player) -> void:
	if not is_inside_tree():
		return
	for n in get_tree().get_nodes_in_group("enemies"):
		if n is StabStatue:
			var st := n as StabStatue
			var sxl := (st.xl >> 3) << 3
			var syt := (st.yt >> 3) << 3
			if tx >= sxl and tx < sxl + 16 and ty >= syt and ty < syt + 16:
				st.force_stab(player)


## sign_(cond): 1 for true, -1 otherwise (zero counts negative).
static func _sign_(cond: bool) -> int:
	return 1 if cond else -1


# --------------------------------------------------------------- PC helpers

## Ganon2_update_1: clamp the PC's centre to min(x, body.xl - (csRgt1X - x)),
## 7 px as a man, 5 as a cucco, and set CS_RGT + zero a rightward hspd when his right
## sensors are inside the body. GM `if (hspd_dir)` is a TRUTHINESS test —
## hspd_dir -1 is FALSY (gml-reference trap #1), so only dir +1 qualifies.
func _pc_clamp(player: Player) -> void:
	if player == null or player.state != Player.PC_state.NORMAL:
		return
	var pc_cx := player.xl + 8
	var new_cx := mini(pc_cx, xl - ((player.cs_rgt[0] as Vector2i).x - 8))
	if new_cx != pc_cx:
		player.xl = new_cx - 8
		player.position.x = player.xl
	player.update_cs()
	if player.hspd_dir == 1:
		var body := Rect2(xl, yt, WW, HH)
		if body.has_point(Vector2(Vector2i(player.xl, player.yt) + (player.cs_rgt[0] as Vector2i))) \
				or body.has_point(Vector2(Vector2i(player.xl, player.yt) + (player.cs_rgt[1] as Vector2i))):
			player.cs |= 1                      # CS_RGT (port bit 1 = right)
			if player.hspd < 0x80:
				player.hspd = 0


## Ganon2_update_2: once the PC is grounded and not mid-swing, freeze him
## (IDLE + full lock) for the death cutscene.
func _pc_lock_ctl(player: Player) -> void:
	if player == null:
		return
	if player.ogr == 0 and (player.attack_phase & 3) == 0:
		player.attack_phase = 0
		player.hspd = 0
		player.behavior = Player.Behavior.IDLE
		player.pc_lock = true


# ------------------------------------------------------------------- tick

func tick(player: Player) -> void:
	if dead:
		return
	if timer > 0:
		timer -= 1
	if timer1 > 0:                              # Ganon2_update.gml:4-5
		timer1 -= 1
	if timer2 > 0:
		timer2 -= 1
	_tick_puffs()

	match sub_state:
		SS.RM_ENTER:
			_ss_rm_enter(player)
		SS.INTRO1:
			_ss_intro1()
		SS.INTRO2:
			_ss_intro2(player)
		SS.BATTLE:
			_battle(player)
		SS.POST_BATTLE1:
			_ss_post_battle1(player)
		SS.POST_BATTLE2:
			_ss_post_battle2(player)
		SS.EXPLODE_BODY:
			_ss_explode_body(player)
		SS.NF_FALL:
			_ss_nf_fall()
		SS.NF_LEAVE1:
			_ss_nf_leave1()
		SS.NF_LEAVE2:
			_ss_nf_leave2()
		SS.NF_LEAVE:
			_ss_nf_leave(player)
		SS.DONE:
			if timer == 0:
				if player != null:
					player.pc_lock = false      # (:465)
				dead = true                     # state = 0 (:466) — silent
				queue_free()                    # despawn, NO XP payout
		_:
			pass                                # DIALOGUE1/2, INTRO3: empty (GM)

	# tail (Ganon2_update.gml:478-481): udp/stun flash while the body lives
	if sub_state < SS.EXPLODE_BODY:
		_place_box()
		vitals_tick()

	position = Vector2(xl, yt)
	queue_redraw()
	if _fx_under != null:
		_fx_under.queue_redraw()
		_fx_over.queue_redraw()


## Ganon2_udp: can_draw_self on; aura palette seq (stun inverts); the crystal
## sprite/palette resolve happens at draw from crystal_sprite_state.
func udp() -> void:
	can_draw_self = true
	var v := stun_timer if stun_timer > 0 else GameObj.gcounter1
	v = (v >> 2) & 3
	if stun_timer > 0:
		v ^= 3
	aura_idx = v


# ----------------------------------------------------------------- states

## RM_ENTER (update:10-27): wait for the PC grounded after the pit drop.
## GM locks all-but-vspd during the fall (PC_LOCK 16777211, init1:144) via
## Player.pc_lock_bits; the FULL lock (:22) lands once grounded.
func _ss_rm_enter(player: Player) -> void:
	crystal_can_draw = true
	if player != null:
		player.pc_lock_bits = PC_LOCK_RM        # g.pc_lock = PC_LOCK (:13), every frame
		player.x_scale = 1                      # pc.xScale = 1 (:14)
	if timer > 0:
		return
	if player != null and player.ogr == 0:
		player.pc_lock = true                   # g.pc_lock = PC_LOCK_ALL (:22)
		player.behavior = Player.Behavior.IDLE  # PC_set_behavior(IDLE) (:23)
		player.hspd = 0
		timer = 0xC0                            # 192f stare-down (:25)
		sub_state = SS.INTRO1


## INTRO1 (update:37-44): the stare-down, then arm the shake delay.
func _ss_intro1() -> void:
	crystal_can_draw = true
	if timer > 0:
		return
	timer = dur9                                # DUR9 $80 / $10 refought
	sub_state = SS.INTRO2


## INTRO2 (update:53-84): continuous shake + _BridgeCrumble every 8f; after
## the delay he steps LEFT 1px every 4 frames until centre <= StartBattle_X
## -> locks clear, battle music, BATTLE.
func _ss_intro2(player: Player) -> void:
	crystal_can_draw = true
	BossDirector.set_shake(0x10, 1, 1)
	if (GameObj.gcounter1 & 3) == 0 and (GameObj.gcounter1 & 4):
		GameAudio.play_file("snd_Crumble_Bridge_1a.wav", 0.5, self)
	if timer > 0:
		return
	if (GameObj.gcounter1 & 3) == 0:
		xl -= 1                                 # set_xy(id, x-1, y) (:68)
		if _cx() <= start_battle_cx:
			if player != null:
				player.pc_lock = false          # g.pc_lock = 0 (:72)
			BossDirector.shake_timer = 0                     # Ganon2_update.gml:56-58
			BossDirector.shake_sx = 0
			BossDirector.shake_sy = 0
			var mn := get_parent()
			if mn != null and mn.has_method("_play_music"):
				mn._play_music("_Ganon2")       # Boss_play_battle_music; theme
												# "_Ganon2" = mus_Shadow_Link_1a
												# (Audio_Create.gml), NO intro
												# (init1:25 MusicBattle_INTRO=0)
			timer = 0
			sub_state = SS.BATTLE


# ----------------------------------------------------------------- battle

func _battle(player: Player) -> void:
	# (NO HP bar: update_battle:8 `//if (hp) Boss_HPBar_udp();` commented out)
	if crystal_timer > 0:                       # :13-14
		crystal_timer -= 1
	# ---- advance + wall-eating (:18-68)
	if cur_hp > 0:
		adv_rate = clampi(ADV_MIN + int(round(
			float((max_hp - cur_hp) * (ADV_MAX - ADV_MIN)) / max_hp)), ADV_MIN, ADV_MAX)
		adv_sub += adv_rate
		if adv_sub > 0xFF:
			adv_sub &= 0xFF
			xl -= 1                             # set_xy(id, x-1, y) (:31)
			var removed := false
			for i in range((HH >> 3) - 1, -1, -1):
				var py := (yt + 4) + (i << 3)
				if collide_solid_grid(xl + 1, py) != 0:
					removed = true
					var tx := (xl >> 3) << 3
					var ty := (py >> 3) << 3
					_tile_clear(tx, ty)
					_pop_stab_statues(tx, ty, player)
			if removed:
				BossDirector.set_shake(0x08, 1, 1)
				_combo1_7()                     # :62-65
	_place_box()                                # :72-74
	_pc_clamp(player)                           # :78
	_crystal_fade()                             # :91-138
	if cur_hp > 0:
		_slot_fire(player)                      # :149-214
		if _crystal_damage(player):             # :218-274
			return                              # hp 0: GM `exit`
		_crush(player)                          # :280-309


## The crystal fade machine (update_battle:91-138).
func _crystal_fade() -> void:
	match crystal_fade_state:
		0:                                      # opaque
			crystal_can_draw = true
			if crystal_timer > 0 or cur_hp <= 0:
				return
			crystal_can_draw = false
			crystal_timer = DUR1
			crystal_fade_state = 2
		1:                                      # fade in
			crystal_can_draw = (GameObj.gcounter1 & FADE_TIMING) != 0
			if crystal_timer > 0:
				return
			crystal_can_draw = true
			crystal_fade_state = 0
			if crystal_position != 0:
				crystal_timer = DUR5 + (GmEngineRng.irandom(2) << 4) + 5   # 260..292 (:86)
				timer2 = DUR7                   # vulnerability grace (:115)
			else:
				crystal_timer = DUR4 + GmEngineRng.irandom(16) * _sign_(GmEngineRng.irandom(1) == 1)   # :90
		2:                                      # fade out
			crystal_can_draw = (GameObj.gcounter1 & FADE_TIMING) != 0
			if crystal_timer > 0:
				return
			crystal_can_draw = false
			crystal_fade_state = 1
			if crystal_position != 0:
				crystal_position = 0
				crystal_timer = DUR4 - GmEngineRng.irandom(16)   # :108
			else:
				crystal_position = int(GmEngineRng.choose([1, 2, 3]))   # choose(1,2,3) (:112)
				crystal_timer = DUR4


## Slot projectiles (update_battle:149-214). Cadence: 64f for the Bullet1/
## Rock1/SwordBeam class (isVal at :158), 128f otherwise (SpikeBall1/Flame2).
## Spawn (:170-171): _x = other.xl - (abs8b(hspd)>>4) - max(1, ww_>>2), then
## set_xy(id, _x, _y) = the shot's CENTRE at (_x, slot centre y). Inside
## `with (GOC1_create(...))` the bare ww_ is the SHOT's (other.xl is Ganon2's):
## 8x16 shots (Flame2, Rock1) ww_ 4 -> max(1, 1) = 1 -> _x = xl - 2 - 1; the
## 16x16 SpikeBall1 ww_ 8 -> max(1, 2) = 2 -> _x = xl - 2 - 2 (all fire at
## |hspd| $20 -> >>4 = 2). Speed bytes (:174-198):
## SpikeBall1 ver 2 hspd -$20, vspd ±$20; Flame2 hspd -$20 vspd $FC;
## Rock1 hspd -$20 vspd 0.
func _slot_fire(_player: Player) -> void:
	if crystal_position == 0 or crystal_fade_state != 0:
		return
	var pk: String = SLOT_PROJ[crystal_position]
	if (crystal_timer & (shot_cadence(pk) - 1)) != 0:
		return
	var mn := get_parent()
	if mn == null or not mn.has_method("spawn_enemy_shot"):
		return
	var ccy := _cy() + SLOT_OFF[crystal_position].y
	# port (xl, yt) from the GM centre: an 8x16 shot is centre - (ww_ 4, hh_ 8);
	# the energyball keeps the port's centre - (4, 4) box (Projectile.gm_xl)
	var cx: int
	var py: int
	if pk == "energyball":
		cx = xl - 2 - 2
		py = ccy - 4
	else:
		cx = xl - 2 - 1
		py = ccy - 8
	var pr = mn.spawn_enemy_shot(pk, cx - 4, py, -1, self)
	if pr == null:
		return
	# only the SpikeBall1 branch draws (sign_(irandom(1)), :150); Flame2/Rock1
	# set fixed bytes (:152-168)
	var sb := shot_bytes(pk, pk == "energyball" and GmEngineRng.irandom(1) == 1)
	pr.hspd = sb.x
	pr.vspd = sb.y


## Fire cadence (update_battle:157-161): 64f for the Bullet1/Rock1/SwordBeam
## class (`isVal(_OBJ, Bullet1, Rock1, SwordBeam)` -> $1<<6), 128f otherwise
## (SpikeBall1/Flame2 -> $1<<7).
static func shot_cadence(pk: String) -> int:
	return 1 << 6 if pk == "rock1" else 1 << 7


## Slot speed bytes (update_battle:174-198): SpikeBall1 hspd (-HSPD1)&$FF =
## $E0, vspd VSPD1*sign_(irandom(1)) = ±$20 (HSPD1 = VSPD1 = $20,
## SpikeBall1_init_1.gml:8-9); Flame2 hspd -$20, vspd $FC; Rock1 hspd -$20,
## vspd 0.
static func shot_bytes(pk: String, coin: bool) -> Vector2i:
	match pk:
		"energyball":
			return Vector2i(0xE0, 0x20 if coin else 0xE0)
		"flame2v1":
			return Vector2i(0xE0, 0xFC)
		"rock1":
			return Vector2i(0xE0, 0)
	return Vector2i.ZERO


## The 4x6 crystal hurtbox + one-hit latch (update_battle:218-274).
## Returns true when the killing hit lands (GM `exit`).
func _crystal_damage(player: Player) -> bool:
	if timer2 != 0:                             # vulnerability delay (:218)
		return false
	var ccx := _cx() + SLOT_OFF[crystal_position].x
	var ccy := _cy() + SLOT_OFF[crystal_position].y
	var hit := false
	if crystal_position != 0 and crystal_fade_state == 0 \
			and player != null and Player.hp > 0:
		var sw: Rect2 = player.sword_box()      # SwordHB_collidable + bits&3
		if sw.size.x > 0 and (player.attack_bits() & 3) != 0 \
				and sw.intersects(Rect2(ccx - 2, ccy - 3, 4, 6)):
			hit = true
	if not hit:
		_sword_latch = false                    # cs &= ~CS_SW1 (:272)
		return false
	if _sword_latch:                            # one hit per swing (cs & $20)
		return false
	_sword_latch = true
	player.control1_timer = 0x18                # pc.Pushback_DURATION (PC_init:595)
	if (player.cs & 2) == 0:                    # !(pc.cs & CS_LFT)
		player.hspd = 0xFC                      # -0.25 px/f pushback (:232)
	GameAudio.play("_StrikeEnemy", self)
	cur_hp -= 1
	if cur_hp > 0:
		stun_timer = STUN_DURATION1             # 48 (:240)
		crystal_fade_state = 2
		crystal_timer = DUR2
		return false
	# ---- hp 0 (:246-266)
	SaveGame.set_quest(quest_defeated_key())
	GameAudio.play_file("snd_Death_Enemy_1a.wav", 0.7, self)
	_stop_all_music()
	crystal_position = 0
	crystal_fade_state = 0
	crystal_timer = DUR1
	timer2 = EXPLOSION_DUR3 + 0x30 + 0x30       # 176
	stun_timer = (timer2 - (EXPLOSION_DUR3 - 0x10)) + 0x08   # 120
	timer = 0
	sub_state = SS.POST_BATTLE1
	return true


## Crush (update_battle:280-309): the PC sensor box overlaps the body
## (inflated 1px left) AND a solid sits 1px left of his left sensors ->
## get_stat_max("_Heart") damage, halved when the pinning solid is right of
## LEFT_WALL_XR. Alt damage skips SHIELD/RING mitigation (PC_take_damage.gml:
## 37-40) and PC_take_damage:4 gates on iframes for all callers (see header).
func _crush(player: Player) -> void:
	if player == null:
		return
	var l1x: int = player.xl + player.cs_lft[0].x    # csLft1X (1 as a man, 3 as a cucco)
	var l1y: int = player.yt + player.cs_lft[0].y
	var l2y: int = player.yt + player.cs_lft[1].y
	var r1x: int = player.xl + player.cs_rgt[0].x    # csRgt1X
	var pc_box := Rect2(l1x, l1y, r1x - l1x, l2y - l1y)
	if not Rect2(xl - 1, yt, WW + 2, HH).intersects(pc_box):
		return
	var wx := l1x - 1
	if collide_solid_grid(wx, l1y) == 0 and collide_solid_grid(wx, l2y) == 0:
		return
	var dmg := Player.HP_MAX                    # get_stat_max(STR_Heart)
	if wx >= left_wall_xr:
		dmg >>= 1                               # half away from the true wall
	player.take_damage_from(_cx(), false, ATK, dmg, self)   # PC_take_damage(other, dmg)


# ---------------------------------------------------------- death sequence

## POST_BATTLE1 (update:118-159): crystal death blink + the crystal-slot
## explosion spray; cues at timer2 = DUR3+$30 (combo1($B) + despawn_all_goc),
## DUR3+$04 (_Boss_Explode), DUR3 (crystal solid red).
func _ss_post_battle1(player: Player) -> void:
	crystal_can_draw = true
	_pc_clamp(player)
	_pc_lock_ctl(player)
	if timer > 0:
		return
	crystal_can_draw = (GameObj.gcounter1 & CRYSTAL_TIMING1) != 0
	if timer2 == EXPLOSION_DUR3 + 0x30:
		_combo1_b()
		_despawn_all_goc()
	if timer2 == EXPLOSION_DUR3 + 0x04:
		GameAudio.play("_Boss_Explode", self)
	if timer2 == EXPLOSION_DUR3:
		crystal_sprite_state = 2                # solid red
	# Ganon2_update.gml:97 `avail_uidx_goc(32) != -1`: the puff takes a slot
	# of the shared 32-slot pool (BossExplosion runs Projectile_init)
	var pslot := -1
	if (timer2 & 1) and timer2 <= EXPLOSION_DUR3:
		pslot = Projectile.claim_slot(self)
	if pslot != -1:
		# spray around the crystal home slot (:99-108; offsets verbatim,
		# +8/+8 converts the GOC top-left to the puff centre)
		# (Crystal_position = 0 since the kill, update_battle.gml:208;
		# irandom(15) / irandom(31) at :100 / :104)
		var px := _cx() + SLOT_OFF[0].x + (GmEngineRng.irandom(15) - 8) + 6 - 8 + 8
		var py := _cy() + SLOT_OFF[0].y + (GmEngineRng.irandom(31) - 7) - 2 - 6 - 8 + 8
		_puffs.append([px, py, 15, pslot])
	if timer2 == 0:
		stun_timer = 0
		timer = 0x10                            # timing tweak (:156)
		sub_state = SS.POST_BATTLE2


## POST_BATTLE2 (update:167-188): death combo, arm the body explosion.
func _ss_post_battle2(player: Player) -> void:
	crystal_can_draw = (GameObj.gcounter1 & CRYSTAL_TIMING1) != 0
	_pc_clamp(player)
	_pc_lock_ctl(player)
	if timer > 0:
		return
	Palette.change_room_mob("PUR", Palette.MOB_RED1)   # Ganon2_update.gml:126-129
	_combo1_c()                                 # :180
	stun_timer = 0x28 + 0x10                    # 56 (:181-182)
	timer2 = EXPLOSION_DUR2                     # 160
	timer1 = (timer2 - EXPLOSION_CUE2) + 1      # 41 — explode-sound delay
	timer = 0
	sub_state = SS.EXPLODE_BODY


## EXPLODE_BODY (update:197-286): 1-2 puffs per odd frame across the body;
## screen flash + _Boss_Explode + long shake at timer1 cue; the body draws
## while timer2 >= CUE7, flickers (timer2 & 2) down to CUE6, then hides and
## the crystal DETACHES at its home-slot world position.
func _ss_explode_body(player: Player) -> void:
	crystal_can_draw = (GameObj.gcounter1 & CRYSTAL_TIMING1) != 0
	form3_can_draw = true
	form3_sprite_idx = 0
	_pc_lock_ctl(player)
	if timer > 0:
		return
	if (timer2 & 1) and timer2 < EXPLOSION_DUR1:
		var t := 0x0C
		var off := -6
		if timer2 < t:
			off += -0xC
		var count := 1 + (1 if (timer2 >= t and timer2 <= 0x40) else 0)
		for i in range(count - 1, -1, -1):
			var bslot := Projectile.claim_slot(self)   # :159-162 avail_uidx_goc gate
			if bslot == -1:
				break
			var o := off
			if i == 0 and count > 1:
				@warning_ignore("integer_division")
				o = -(((WW >> 1) + off) / 3)    # div 3 (:217)
			# Ganon2_update.gml:167-168: x + irandom(ww_+_off) * sign_(irandom(1))
			# (irandom is INCLUSIVE: ww_+_off+1 values)
			var rx := _cx() + GmEngineRng.irandom((WW >> 1) + o) * _sign_(GmEngineRng.irandom(1) == 1)
			var ry := _cy() + GmEngineRng.irandom((HH >> 1) + o) * _sign_(GmEngineRng.irandom(1) == 1)
			rx = GameObj.gm_clamp(rx, xl + absi(o), xl + WW - absi(o))
			ry = GameObj.gm_clamp(ry, yt + absi(o), yt + HH - absi(o))
			# GM -8/-7 to GOC top-left, +8/+8 back to the puff centre
			_puffs.append([rx, ry + 1, 15, bslot])
	if timer1 == 1:
		timer1 = 0
		var mn := get_parent()
		if mn != null and mn.has_method("screen_flash"):
			mn.screen_flash(BossDirector.SHAKE_FLASH_CUE)
		if player != null:
			player.spell_flash_timer = BossDirector.SHAKE_FLASH_CUE
		GameAudio.play("_Boss_Explode", self)
		BossDirector.set_shake(maxi(0x10, timer2 - 0x10), 2, 1)
	if BossDirector.shake_timer > 0:                         # strength ramp (:243-246)
		var r := 1 if (BossDirector.shake_timer >= 8 and BossDirector.shake_timer <= 0x40) else 0
		BossDirector.shake_sx = 2 + r
		BossDirector.shake_sy = 1 + r
	can_draw_self = false
	if timer2 >= EXPLOSION_CUE6:
		if timer2 >= EXPLOSION_CUE7 or (timer2 & 2):
			vitals_tick()                       # fade flicker (re-enables draw)
		_pc_clamp(player)
	else:
		if not crystal_detached:                # :267-273
			crystal_detached = true
			crystal_x = _cx() + SLOT_OFF[0].x
			crystal_y = _cy() + SLOT_OFF[0].y
	if timer2 == 0:
		can_draw_self = false
		timer1 = 0x30                           # delay the crystal drop (:281)
		timer = 0
		sub_state = SS.NF_FALL


## Ganon2_update_5: the detached crystal's fall (4.4 sub-add, terminal $50).
func _crystal_fall(limit: int) -> void:
	var diff := _sign_((crystal_y + 5) < (ground_y_gm - (SLIME_H_ << 1)))
	crystal_vspd = GameObj.gm_clamp(crystal_vspd + diff, 0, CRYSTAL_TERM_VEL)
	crystal_y += (crystal_vspd >> 4) & 0xF
	crystal_y = mini(crystal_y, limit)


## NF_FALL (update:295-324): the slime (the instance itself) falls out with
## gravity 2; the crystal starts falling after the timer1 = $30 delay.
func _ss_nf_fall() -> void:
	can_draw_self = false
	crystal_can_draw = (GameObj.gcounter1 & CRYSTAL_TIMING1) != 0
	form3_can_draw = true
	form3_sprite_idx = 0
	if timer > 0:
		return
	if timer1 == 0:
		_crystal_fall(_cy() + CRYSTAL_YOFF1)
	_grav = VSPD_GRAV_C
	_update_y()
	if _cy() + SLIME_H_ >= ground_y_gm:         # Ganon2_update_4
		_grav = 0
		yt = (ground_y_gm - SLIME_H_) - (HH >> 1)   # set_xy(x, GROUND_Y-Slime_H_)
		BossDirector.set_shake(0x8, 0, 1)
		timer2 = FORM3_DUR1                     # 64f landing jiggle
		timer = 0
		sub_state = SS.NF_LEAVE1


## NF_LEAVE1 (update:333-352): the crystal falls to the slime's forehead.
func _ss_nf_leave1() -> void:
	crystal_can_draw = true
	form3_can_draw = true
	form3_sprite_idx = 0
	_crystal_fall(_cy() + CRYSTAL_YOFF1)
	if timer > 0 or timer2 > 0:
		return
	if crystal_y >= _cy() + CRYSTAL_YOFF1:
		crystal_x = _cx()
		crystal_y = _cy() + CRYSTAL_YOFF1
		timer2 = 0x8 + FORM3_DUR2 + 0x8         # 48 (:348)
		timer = 0
		sub_state = SS.NF_LEAVE2


## NF_LEAVE2 (update:361-392): the skull tease — _Cast_Spell + _StrikeEnemy
## sting at timer2 = 8+FORM3_DUR2, then the transparent slime flickers
## (sprite set 1) over the skull composite while timer1 runs.
func _ss_nf_leave2() -> void:
	crystal_can_draw = true
	form3_can_draw = true
	form3_sprite_idx = 0
	if timer > 0:
		return
	crystal_x = _cx()
	crystal_y = _cy() + CRYSTAL_YOFF1
	if timer2 > 0:
		if timer2 == 0x8 + FORM3_DUR2:
			GameAudio.play("_Cast_Spell", self)
			GameAudio.play_file("snd_Strike_Enemy_1a.wav", 0.5, self)
			timer1 = FORM3_DUR2                 # 32
			stun_timer = timer1
		if timer1 > 0 and (timer1 & 2) == 0:
			form3_sprite_idx = 1                # transparent spr — tease
	else:
		timer = 0
		sub_state = SS.NF_LEAVE


## NF_LEAVE (update:401-441): the slime hops right (Ganon2_update_6a: 1-in-8
## chance per grounded frame; hspd = max($20±rand4, pc.HSPD_MAX1+8), vspd =
## $E8±rand4) until its 48x32 rect leaves the view -> pc_lock 0, DONE.
func _ss_nf_leave(player: Player) -> void:
	crystal_can_draw = true
	form3_can_draw = true
	form3_sprite_idx = 0
	if timer > 0:
		return
	crystal_x = _cx()
	crystal_y = _cy() + CRYSTAL_YOFF1
	_grav = VSPD_GRAV_C
	if _cy() + SLIME_H_ >= ground_y_gm:         # grounded (update_4)
		ogr = 0
		yt = (ground_y_gm - SLIME_H_) - (HH >> 1)
		vspd = 0
		if _hop_6a(0x20, 1):
			step_x_44()
			_update_y()
			GameAudio.play("_WalkWater01", self)   # Jump_SOUND1 (Ganon_init_1:55)
	else:
		step_x_44()
		_update_y()
	if _cy() + SLIME_H_ >= ground_y_gm \
			and not _rect_in_view(player, _cx() - SLIME_W_, _cy() - SLIME_H_,
				SLIME_W_ << 1, SLIME_H_ << 1):
		if player != null:
			player.pc_lock = false
		timer = 0
		sub_state = SS.DONE


## Ganon2_update_6a: the 1-in-8 random hop kick.
func _hop_6a(base_h: int, dir: int) -> bool:
	if GmEngineRng.irandom(7) != 0:             # !irandom(7) (update_6a:1)
		return false
	ogr = 1                                     # OGR_JUMP
	var h := base_h + GmEngineRng.irandom(4) * _sign_(GmEngineRng.irandom(1) == 1)
	h = maxi(h, Player.HSPD_MAX1 + 8)           # >= 32
	hspd = (h * dir) & 255
	vspd = (0xE8 + GmEngineRng.irandom(4) * _sign_(GmEngineRng.irandom(1) == 1)) & 255   # :8
	return true


## update_BossExplosion.gml:1-14: the 15-frame puff ends (state 0) and its
## dl_goc1 slot frees (GO_destroy_1a.gml:10-16).
func _tick_puffs() -> void:
	for i in range(_puffs.size() - 1, -1, -1):
		_puffs[i][2] -= 1
		if _puffs[i][2] <= 0:
			Projectile.release_slot(int(_puffs[i][3]), self)
			_puffs.remove_at(i)


# -------------------------------------------------------------------- draw

func _draw() -> void:
	# body + face + brow slot, all under the body's PI_MOB_RED material
	# (Ganon2_draw.gml:64-73). NO HP bar (update_battle:8).
	if not can_draw_self:
		return
	if _tex.get("body") != null:
		draw_gm(_tex["body"], false)
		if _tex.get("face") != null:
			draw_gm(_tex["face"], false)
	else:
		draw_rect(Rect2(0, 0, WW, HH), Color(0.5, 0.15, 0.1))
	var st: Texture2D = _tex.get("slot")
	if st != null:                              # home slot art (8x8, org 4,4)
		draw_texture(st, Vector2((WW >> 1) + SLOT_OFF[0].x - 4,
			(HH >> 1) + SLOT_OFF[0].y - 4))


## Under-layer (GM Ganon2_draw.gml:8-58): skull tease -> detached crystal ->
## slime. Local coords are relative to (xl, yt).
func _draw_under(fx: GanonUnderFx) -> void:
	var lx := WW >> 1                           # body centre, local
	var ly := HH >> 1
	if form3_can_draw and form3_sprite_idx == 1:
		# draw_skull_1a(x,y,1,1, PI_MOB_RED, 1): preset 1 = Mouth2a at y+1,
		# the 5 skull layers at y+0 (draw_skull_1a.gml preset table)
		var mo := _mob_tex("sk_Mouth2a", "RED")
		if mo != null:
			fx.draw_texture(mo, Vector2(lx - 12, (ly + 1) - 12))
		for n in ["sk_Horns1a", "sk_Main1a", "sk_Nose1a", "sk_Eyes1a", "sk_Pupils2a"]:
			var t := _mob_tex(n, "RED")
			if t != null:
				fx.draw_texture(t, Vector2(lx - 12, ly - 12))
	if crystal_can_draw and crystal_detached:
		# GM consumes Crystal_can_draw here (:18) so the attached branch
		# (over-layer) skips — the port keys the same split off crystal_detached
		var ct := _crystal_tex()
		if ct != null:
			fx.draw_texture(ct, Vector2((crystal_x - xl) - 4, (crystal_y - yt) - 8))
	if form3_can_draw:
		# sprite row per phase (:26-46): FALL squished; LEAVE1 jiggle
		# (timing doubles in the last quarter); LEAVE2 reg; LEAVE hop toggle
		var row := 1
		match sub_state:
			SS.NF_FALL:
				row = 1
			SS.NF_LEAVE1:
				var timing := (1 + (1 if timer2 <= (FORM3_DUR1 >> 2) else 0)) << 3
				row = 1 if (timer2 & timing) else 0
			SS.NF_LEAVE2:
				row = 0
			SS.NF_LEAVE:
				row = 0 if (GameObj.gcounter1 & 0x10) else 1
		var sl: Texture2D = _tex.get("sl_%d_%d" % [form3_sprite_idx, row])
		if sl == null:
			sl = _tex.get("sl_0_0")
		if sl != null:
			# transparent set + stun -> the flash palettes (:49-51)
			var phase := Palette.flash_phase(stun_timer) if form3_sprite_idx == 1 else -1
			var baked := _slime_baked(sl, Palette.flash_material(phase) if phase >= 0 else null)
			fx.draw_texture(baked, Vector2(lx - SLIME_W_, ly - SLIME_H_))


## Over-layer (GM Ganon2_draw.gml:77-93): aura + the ATTACHED crystal at its
## slot, plus the explosion puffs (GOC stand-ins, drawn above the body).
func _draw_over(fx: GanonOverFx) -> void:
	if crystal_can_draw and crystal_sprite_state != 0 and not crystal_detached:
		var sx := (WW >> 1) + SLOT_OFF[crystal_position].x
		var sy := (HH >> 1) + SLOT_OFF[crystal_position].y
		if crystal_position != 0 and crystal_fade_state != 1 and (GameObj.gcounter1 & 1):
			var at := _mob_tex("aura", ["ORG", "RED", "BLU", "PUR"][aura_idx])
			if at != null:                      # aura every other frame (:85-90)
				fx.draw_texture(at, Vector2(sx - 8, (sy - 1) - 8))
		var ct := _crystal_tex()
		if ct != null:
			fx.draw_texture(ct, Vector2(sx - 4, sy - 8))
	for p in _puffs:                            # usd_BossExplosion: small 8f -> big
		# DRAW_YOFF 1 (Projectile_init.gml:7)
		Projectile.draw_puff(fx, _mob_tex("ex_a" if (p[2] & 8) else "ex_b", "ORG"),
			Vector2(p[0] - xl, p[1] - yt + 1))


func _crystal_tex() -> Texture2D:
	match crystal_sprite_state:
		1: return _mob_tex("cr_b", "BLU")
		2: return _mob_tex("cr_a", "RED")
		3: return _mob_tex("cr_a", ["ORG", "RED", "BLU", "PUR"][(GameObj.gcounter1 >> 1) & 3])
	return null


## Bake the slime art through the scene's PI_BGR1 swap material (one
## CanvasItem = one material, so the pale palette is baked per-texture the
## way Palette.baked_mob_texture does it).
static var _slime_bake_cache := {}

func _slime_baked(tex: Texture2D, mat: Material = null) -> Texture2D:
	if mat == null:
		mat = _mat_bgr1
	if not (mat is ShaderMaterial):
		return tex
	var key := "%s|%d" % [tex.resource_path, mat.get_instance_id()]
	if _slime_bake_cache.has(key):
		return _slime_bake_cache[key]
	var from_arr: PackedColorArray = (mat as ShaderMaterial).get_shader_parameter("c_from")
	var to_arr: PackedColorArray = (mat as ShaderMaterial).get_shader_parameter("c_to")
	if from_arr == null or to_arr == null:
		return tex
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			for i in mini(from_arr.size(), to_arr.size()):
				if c.is_equal_approx(from_arr[i]):
					var to := to_arr[i]
					to.a = c.a
					img.set_pixel(x, y, to)
					break
	var out := ImageTexture.create_from_image(img)
	_slime_bake_cache[key] = out
	return out
