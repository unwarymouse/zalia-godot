class_name BossRebonack
extends GameObj
## Rebonack (Palace 3/6 boss) — from RebonackA/B_update.
## Phase 1: hovering mechanical horse charges between the arena sides
## (RebonackA_update.gml:78-141: 1/16-px accel on even frames toward a side
## target, an 83f +-hspd_SWAY horizontal sway each time hspd crosses 0, a
## Turn_timer flip when facing away from the PC); the rider is the target. At half HP he dismounts:
## the horse leaves and a blue Iron Knuckle fencer (phase 2) finishes the duel.

const WW := 48   # horse front+back halves (contact box)
const HH := 32
const HSPD_SWAY := 4         # RebonackA_init2.gml:27
const BODY_HB_RGT := 2       # RebonackA_init2.gml:47 BodyHB_IDX_RGT
const BODY_HB_LFT := 13      # RebonackA_init2.gml:46 BodyHB_IDX_LFT
const SHIELD_HB := 5         # RebonackA_init2.gml:50 ShieldHB_IDX
const LANCE_W := 15          # SwordHB_W = 14 + g.HB_ADJ_W 1 (init2:52, g_Create:258)
const LANCE_H := 2           # SwordHB_H = 1 + g.HB_ADJ_H 1 (init2:53, g_Create:259)
const SWAY_TIMER := 83       # RebonackA_update.gml:124 (hspd reaches 0)

## GM placement = sprite 539 spr_Placement_32x32 (RebonackA data_go_prop1 row,
## GameObjectData_Create.gml:834) -> draw anchor (x, y) = (xl+16, yt+16). The
## three 32x32 layers (314 front / 315-316 back / 317 rider, all origin 16,16)
## compose by canvas slotting at that single point.
var ww := 32                 # _anchor() reads these for draw_gm
var hh := 32

## RebonackA_init2.gml:35 XOFF_DATA = "00FEFCFAF8FAFCFE0002040608060402" --
## 16 signed bytes; idx = Turn_timer >> 2 (+8 selects the mirrored half).
const XOFF_DATA := [0, -2, -4, -6, -8, -6, -4, -2, 0, 2, 4, 6, 8, 6, 4, 2]
const TURN_DURATION := 32    # RebonackA_init2.gml:11

var facing := -1
var counter := 0
var dead := false
var dismounted := false
var turn_timer := 0          # GM Turn_timer (RebonackA_init2.gml:12)
var proj_token := true       # quest 2: Proj_tokens (RebonackA_init2.gml:61)
## Spawn row "ver" (PalcF_024 = 2): hspd_MAX = 48 + ((ver == 2) << 3)
## (RebonackA_init2.gml:28). main sets it from the spawn row.
var ver := 1
## RebonackA_init2.gml:44 target_side = facing_dir (after the arena anchor);
## `if (target_side)` is GML-truthy only for +1 (-1 is falsy), :109-116.
var target_side := -1
## The GameObjectB `timer` (sway countdown); the dl_gob1 pump decrements it
## BEFORE scr_step every frame (update_GameObjectMgr.gml `if (timer) timer--`).
var move_timer := 0
var _cs16 := false           # cs & 16 from GOB_body_collide_pc_body_1a (read next update)
var _knuckle: RebonackKnight

# ---- phase-2 riderless horse (residue R1 item 3) -----------------------------
## After the dismount GM keeps the RebonackA instance alive as the horse:
## behavior = 1 (udp:16-30 -> Back_SPRITE2 316 spr_Rebonack_2b, Rider_sprite 0),
## hspd = (16 * facing_dir) & 255 drift (RebonackA_update:174), hover bob
## (update_hover -> get_hover_y_adj(2)), sword-clank (GOB_shield_collision_1a,
## :41) and NO contact damage (:51-57 is phase-1 only). Fully off-screen
## horizontally -> phase 3, hidden for good (:181-184, ocsH1 about ww_ = 16).
## When the knight dies on-screen, the horse mirrors the knight's explosion at
## its own position for Explode_DURATION = 32 exploding frames, its body
## fading after 16 (RebonackA_draw:11-53, Explode_DURATION RebonackA_init2:13).
const EXPLODE_DURATION := 32   # RebonackA_init2.gml:13
var horse_parked := false      # phase 3 (:181-184)
var explode_ctr := 0           # RebonackA_draw Explode_counter
# RebonackA_udp.gml with GO_udp_1: what the horse is drawn with
var udp_xs := 1                # xScale
var udp_front := 0             # Front_xoff
var udp_back := 0              # Back_xoff
var udp_rider := 0             # Rider_yoff
var udp_riderless := false     # Back_SPRITE2 and no Rider_sprite
var _mirror_fx: MirrorFx = null

static var _tex := {}


## Shared boss frame (BOSS_CHAIN_PLAN): WAITING/SEALING/INTRO/DUEL.
var director := BossDirector.new()


func _init() -> void:
	director.start_timer = 255          # Boss_update_start per-boss intro
	cs_top = [Vector2i(8, 0), Vector2i(40, 0)]
	cs_btm = [Vector2i(8, 32), Vector2i(40, 32)]
	cs_rgt = [Vector2i(47, 8), Vector2i(47, 24)]
	cs_lft = [Vector2i(1, 8), Vector2i(1, 24)]
	oneway_uses_vsub = true
	# mounted phase HP 16 = dl_HP[10]; XP awarded by phase 2. QUEST 2:
	# HP_IDX += 4 -> dl_HP[14] = 28 (RebonackA_init2.gml:15-17; the ver-1
	# XP_IDX += 2 at :22-26 rides A's never-paid slot — nothing owed).
	set_vitals(28 if SaveGame.quest_num > 1 else 16, 0)
	# data row Rebonack01A (GameObjectData_Create.gml:835-836): atk 4; the
	# init2 BodyHB_idx = BodyHB_IDX_LFT 13 (RebonackA_init2.gml:48). A PRXM
	# spawn re-applies both through set_combat; the PRIO path keeps these.
	attack_level = 4
	body_hb_idx = BODY_HB_LFT
	# RebonackA is a Boss (obj 29 chain Rebonack01A -> Boss 25). is_boss guards the
	# horse from the phase-2 knight's boss death chain-kill (boss_death_tick /
	# Boss_update_end kills every live non-boss gob) so it survives to mirror the
	# knight's explosion and open the gate. The horse never runs die_start /
	# boss_death_tick itself (it self-frees when the knight is gone), so is_boss is
	# otherwise inert here.
	is_boss = true
	apply_mob_palette("BLU")
	if _tex.is_empty():
		_tex["front"] = load("res://assets/enemies/spr_Rebonack_1a_0.png")
		_tex["back"] = load("res://assets/enemies/spr_Rebonack_2a_0.png")
		_tex["back2"] = load("res://assets/enemies/spr_Rebonack_2b_0.png")  # 316: empty saddle
		_tex["rider"] = load("res://assets/enemies/spr_Rebonack_Rider_0.png")


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


var _anchored := false


## set_combat (main's PRXM populate tail) carries the spawn row's ver: keep it
## for hspd_MAX / the knight tier, and ver 2's PI_MOB_PUR (init2:3-5).
func set_combat(nm: String, v: int) -> void:
	ver = v
	if v == 2 and pal_override == "":
		pal_override = "PUR"
	super.set_combat(nm, v)


func _ready() -> void:
	if ver == 2:                                 # RebonackA_init2.gml:3-8
		Palette.change_room_mob("PUR", ["#FCFCFC", "#010101", "#24188C", "#010101"])
		apply_mob_palette("PUR", dungeon_scene)
	var mn := get_parent()
	if _anchored or mn == null or solid.is_empty() or director.arena_x < 0:
		return
	var pc = mn.get("player") if "player" in mn else null
	if pc != null:
		var view_yc: int = GmView.yc()   # Boss_init_2.gml:10 / Boss_init_2a.gml:1 viewYC() (view placed before objects)
		anchor_spawn(pc.xl + 8, view_yc)


## RebonackA_init2.gml:88-95 anchor:
##   var _DIST = ($05<<3) * sign_(arena_w==PAGE_W);   // +40 iff arena_w==256,
##       _DIST = (arena_w>>1) + _DIST;                //   -40 otherwise (sign_(0)=-1)
##   Boss_init_2b(_DIST);                             // side away from the PC
##   facing_dir = -sign_(x-arena_x);                  // face the arena centre
##   set_xy(id, x, y-2);   // ":95 MOD: Rebonack seems a little low..."
## Placement sprite 539 spr_Placement_32x32 -> ww_ = 16. The old main.gd -16
## hand offset is replaced by this GM-exact -2.
func anchor_spawn(pc_x: int, view_yc: int = -1) -> void:
	_anchored = true
	director.prepare_arena(self, view_yc)      # Boss_init_2 runs first (init2 order)
	var dist := (director.arena_w >> 1) + (0x28 if director.arena_w == 256 else -0x28)
	var xc := director.init_2b_xc(xl + 16, pc_x, dist)
	xl = xc - 16
	# -sign_(x - arena_x): boss right of centre -> face LEFT; sign_(0) = -1 -> +1
	facing = -1 if xc > director.arena_x else 1
	yt -= 2
	target_side = facing                       # RebonackA_init2.gml:44
	position = Vector2(xl, yt)
	udp()


func tick(player: Player) -> void:
	if dead:
		return
	if move_timer > 0:
		move_timer -= 1                        # update_GameObjectMgr pump
	# RebonackA_update.gml:16-20: only PHASE 1 waits on the boss lock
	# (Boss_update_start); phases 2/3 run whatever the director state
	if not dismounted and not director.frame_gate(self, player):
		vitals_tick()
		# RebonackA_update.gml:6-14: before the lock (Boss_update_start) and
		# while start_timer runs (the gate close + intro), phase 1 hovers,
		# sways and moves: update_hover, update_sway, updateX.
		if not dismounted:
			_hover()
			_sway()
			step_x_44()
		position = Vector2(xl, yt)
		queue_redraw()
		return
	if dismounted:
		# fight end: the knight's whole death chain finished (GM phase 4 fires
		# at reboB state_DROP timer 1 / the gate going, RebonackA_update:185-198).
		# The knight pays its own xp at its DROP end (boss_death_tick).
		# :191-198 phase 4 also fires at once when no ArenaGate exists
		if _knuckle == null or not is_instance_valid(_knuckle) or not (director.quiet or _arena_gate_exists()):
			dead = true
			queue_free()
			return
		# RebonackA_draw.gml:35-52 counts the pictures that show a mirrored puff. Nothing has
		# moved since the last picture yet, so this is that picture's count.
		if not mirror_puffs().is_empty():
			explode_ctr += 1
		if _mirror_fx != null:
			_mirror_fx.queue_redraw()
		counter = (counter + 1) & 255
		# GameObjectB_step.gml:7 GO_update_cam_vars before the update
		var o2 := GmView.ocs(xl + 16, yt + 16, 32, 32)
		if not horse_parked:
			vitals_tick()                      # :40 update_EF11
			# :41-44 GOB_shield_collision_1a: a clank exits the update
			if _shield_clank(player):
				position = Vector2(xl, yt)
				queue_redraw()
				return
			_hover()                           # :45 update_hover
			# :47-50 updateX only while reboB is state_NORMAL
			if _knuckle.dstate == GameObj.DState.NORMAL:
				step_x_44()
			# :181-184 `!ocsH1(id) && phase == 2` -> phase 3 (parked, undrawn)
			if not GmView.ocs_h1(o2):
				horse_parked = true
		if turn_timer > 0:
			turn_timer -= 1                    # :187-189 (phase 2 / 3)
		position = Vector2(xl, yt)
		queue_redraw()
		return
	counter = (counter + 1) & 255
	vitals_tick()                                       # :40 update_EF11
	if player == null:
		position = Vector2(xl, yt)
		queue_redraw()
		return
	# GameObjectB_step.gml:7 GO_update_cam_vars: this frame's ocs, taken
	# before the update moves the horse (GO_update_ocs over x = xl + ww_ 16,
	# y = yt + hh_ 16, placement 32x32)
	var o := GmView.ocs(xl + 16, yt + 16, 32, 32)
	# :41-44 GOB_shield_collision_1a (ShieldHB 5, RebonackA_init2.gml:50): a
	# PC sword on the shield clanks and EXITS before hover / move
	if _shield_clank(player):
		position = Vector2(xl, yt)
		queue_redraw()
		return
	# :45-50 update_hover, then updateX on the hspd the previous frame's
	# turn/sway/charge step left
	_hover()
	step_x_44()
	_ef11()                                             # :53 update_EF11
	# :54-57 contact on last frame's cs & 16 (GOB_body_collide_pc_body_1a)
	# (enemy_collide_pc_body.gml = PC_take_damage only: no boss launch here)
	if _cs16 and player.iframes_timer == 0:
		player.take_damage_from(xl + 16, false, attack_level, -1, self)
	# :58-68 mod_RebonackA_HBBalance = 1 (init_mod_control_props.gml:178):
	# `if (facing_dir)` (truthy only for +1) -> BodyHB_IDX_RGT 2, else LFT 13
	body_hb_idx = BODY_HB_RGT if facing == 1 else BODY_HB_LFT
	# :73-76 `if (!ocs) GOB_update_2()` -- only while every sample is on-screen
	if o == 0:
		_gob_update_2(player, o)
	_lance(player)                                      # :77 GOB_sword_collision_1a
	# :143 `else if (hp < HP_CUE)` -- checked EVERY phase-1 update, whatever
	# lowered hp; HP_CUE = dl_HP[HP_IDX] >> 1 (RebonackA_init2.gml:21) =
	# max_hp >> 1 (16 -> 8, quest 2 28 -> 14)
	if cur_hp < (max_hp >> 1):
		_dismount()
		queue_redraw()                                  # the rider is still in this picture
		return
	# :78-92 (hp >= HP_CUE): the facing flips at the Turn_timer midpoint
	if turn_timer == (TURN_DURATION >> 1):
		target_side = -target_side
		facing = target_side
	if turn_timer:
		turn_timer -= 1
	var to_pc := 1 if xl < player.xl else -1           # dir_to_pc.gml
	if not turn_timer and facing != to_pc and ((hspd + 8) & 255) < 17:
		turn_timer = TURN_DURATION - 1
	if move_timer:
		_sway()                                         # :93-100
		if SaveGame.quest_num > 1 and not proj_token:
			proj_token = true
	elif not (GameObj.gcounter1 & 1):
		_charge_step(player)                            # :101-141
	position = Vector2(xl, yt)
	queue_redraw()


## `instance_exists(ArenaGate)` (RebonackA_update.gml:195).
func _arena_gate_exists() -> bool:
	if not is_inside_tree():
		return true                            # detached (probe) horse: no world to ask
	for g in get_tree().get_nodes_in_group("gates"):
		if g is ArenaGate and is_instance_valid(g) and not g.is_queued_for_deletion():
			return true
	return false


## ShieldHB row = [xoff_right, xoff_left, yoff, w, h] (dg_ShieldHB;
## GOB_update_shield_offsets.gml:14-17 column `!facing_dir`: 0 facing right,
## 1 facing left). Row 5 = (17 | 1, 5, 16, 33).
func shield_rect() -> Rect2:
	var r: Array = CombatData.shield_hb(SHIELD_HB)
	var xoff: int = int(r[0]) if facing == 1 else int(r[1])
	return Rect2(xl + xoff, yt + int(r[2]), int(r[3]), int(r[4]))


## GOB_shield_collision_1a.gml:4-19: shield inside the view and the PC
## sword on it -> pc_sword_colliding_solid_body (enemy_shield_clank).
func _shield_clank(player: Player) -> bool:
	if player == null:
		return false
	var r := shield_rect()
	if not GmView.rect_in_view(int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)):
		return false
	return enemy_shield_clank(player)


## GOB_update_2.gml:13-21 -> GOB_update_2a.gml:1-14 (the boss is inside the
## arena, so GOB_is_out_of_bounds_y never despawns it): ocsHV1 ->
## update_EF11; ocsHV2 -> the PC-sword body pass (damage from
## dl_ATTACK_DAMAGE via resolve_sword_hit -> damage_gob) and, unless the
## sword hit a solid body, GOB_body_collide_pc_body_1a sets cs & 16 for the
## next update; else cs &= 15.
func _gob_update_2(player: Player, o: int) -> void:
	if GmView.ocs_hv1(o):
		_ef11()
	if not GmView.ocs_hv2(o):
		_cs16 = false
		return
	resolve_sword_hit(player, body_box())
	# GOB_body_collide_pc_body_1a.gml:1-12: BodyHB set, the update_idx
	# parity frame (GO_can_collide_this_frame), no stun, ocsH2, the PC
	# centre on-screen (!(pc.ocs & 4)), state NORMAL, BodyHB vs PC body
	var pco := GmView.ocs(player.xl + (Player.WW >> 1), player.yt + (Player.HH >> 1),
		Player.WW, Player.HH)
	_cs16 = SpinTrap.can_collide_this_frame(update_idx) and stun_timer == 0 \
		and GmView.ocs_h2(o) and not (pco & 4) \
		and body_box().intersects(player.body_box())


## The lance: RebonackA_udp.gml:33-45 SwordHB_xoff = XOFF_DATA[Turn_timer>>2
## (+8 when facing left)] + 15 when facing right (+HB_ADJ_X 0), SwordHB_yoff
## = 25 (+HB_ADJ_Y 0); SwordHB_W/H = 14+1 / 1+1 (RebonackA_init2.gml:52-53,
## g_Create.gml:256-259).
func lance_rect() -> Rect2:
	var xo := front_xoff() + (15 if facing == 1 else 0)
	return Rect2(xl + xo, yt + 25, LANCE_W, LANCE_H)


## GOB_sword_collision_1a.gml:1-17: the lance on the PC body ->
## enemy_collide_pc_body; a Boss (ancestor 25) hitting a PC with no iframes
## also doubles pc.vspd, turns to the PC and sets pc.hspd = 24 * facing_dir.
func _lance(player: Player) -> void:
	if not lance_rect().intersects(player.body_box()):
		return
	var inv := player.iframes_timer                  # :6 read BEFORE the hit
	player.take_damage_from(xl + 16, false, attack_level, -1, self)   # :7 (gates on iframes itself)
	if inv == 0 and not player.debug_invincible:
		# :8-15 the Boss launch (skipped under the dev INV state, :10), keyed
		# on dir_to_pc (xl compare, dir_to_pc.gml)
		player.vspd = (player.vspd << 1) & 255
		facing = 1 if xl < player.xl else -1
		player.hspd = (24 * facing) & 255


## A mounted Rebonack never reaches state_EXPLODE: a lethal sword hit sets
## state_EXPLODE inside GOB_update_2, but the same update's :143-178 dismount
## puts `state = state_NORMAL` back with hp = 1. The dismounted horse takes
## no damage (its only collision is the shield clank).
func die_start() -> void:
	return


## get_hover_y_adj(2) (RebonackA_update_hover.gml:1): on every 4th g.counter1
## frame y moves sign_(g.counter1 & 16): +1 when bit 4 is set, else -1.
func _hover() -> void:
	if not (GameObj.gcounter1 & 3):
		yt += 1 if (GameObj.gcounter1 & 16) else -1


## RebonackA_update_sway.gml:1-8: hspd = -/+hspd_SWAY by g.counter1 bit 6
## (hspd_impel is write-only for Rebonack: only Boggnipp reads it).
func _sway() -> void:
	hspd = (-HSPD_SWAY & 255) if (GameObj.gcounter1 & 64) else HSPD_SWAY


## RebonackA_update.gml:103-140 (even g.counter1 frames, sway timer idle):
## accelerate 1/16 px/f toward the target_side's padded arena edge until
## +-hspd_MAX; hspd landing on 0 arms the 83f sway. Quest 2 lobs one Flame2
## per token once past sway speed in the charge direction.
func _charge_step(player: Player) -> void:
	var pad := 96
	if director.arena_w > 256:
		pad += 80
	var target_x := (director.arena_xr - pad) if target_side == 1 else (director.arena_xl + pad)
	var dir := 1 if (xl + 16) < target_x else -1    # sign_(x < _TARGET_X), x = xl + ww_
	var hmax := 48 + (8 if ver == 2 else 0)
	if hspd != ((hmax * dir) & 255):
		hspd = (hspd + dir) & 255
		if not hspd:
			move_timer = SWAY_TIMER
	var hs := hspd
	var hdir := -1 if (hs & 128) else 1                   # byte_dir
	var habs := (256 - hs) if (hs & 128) else hs          # abs8b
	if SaveGame.quest_num > 1 and not director.quiet and proj_token and hs and hdir == dir and habs > HSPD_SWAY:
		var mn2 := get_parent()
		if mn2 != null and mn2.has_method("spawn_enemy_shot"):
			proj_token = false
			# QUEST 2 Flame2 (RebonackA_init2.gml:56-69 + update:127-138):
			# _XC = arena_x + Proj_DIST1 * -_DIR (DIST1 = arena_x - (arena_xl+8));
			# Proj_YT = ArenaGate DOOR_Y - 32, else (rm_row0+13)<<3; hspd =
			# round(2.6 * clamp(|pc.x - _XC| >> 3, 3, (arena_w>>3) - 5)) * _DIR,
			# vspd 252.
			var dist1 := director.arena_x - (director.arena_xl + 8)
			var fx := director.arena_x + dist1 * -dir
			var fy := (solid_h - 32 + 13) << 3
			if not director.gates.is_empty():
				fy = int(director.gates[0].door_y) - 32
			var dcells := clampi(absi((player.xl + 8) - fx) >> 3,
				3, (director.arena_w >> 3) - 5)
			# GOC1_create(_XC, Proj_YT) puts the TOP-LEFT there (GOC1_create.gml:44),
			# then set_xy(x - ww_, y) moves it 4 px to the left (:133-135)
			var pr = mn2.spawn_enemy_shot("flame2v1", fx - 4, fy, dir, self)
			if pr != null:
				pr.vspd = 252
				pr.hspd = (roundi(2.6 * dcells) * dir) & 255


func _dismount() -> void:
	dismounted = true
	# phase 2 (RebonackA_update:174-178): the horse stays VISIBLE and drifts at
	# hspd = (16 * facing_dir) & 255 = 1 px/f the way it faced; behavior = 1
	# swaps the saddle art and drops the rider (udp:16-30)
	hspd = (16 * facing) & 255
	cur_hp = 1                                 # :177 hp = 1 (runs even if the create failed)
	if get_parent() == null:
		return
	_mirror_fx = MirrorFx.new()
	_mirror_fx.b = self
	add_child(_mirror_fx)
	# :167-173 a down-stabbing PC on the way UP gets its vspd doubled
	var mn := get_parent()
	var pc = mn.get("player") if "player" in mn else null
	if pc != null and pc.behavior == Player.Behavior.STAB_DOWN and (pc.vspd & 128):
		pc.vspd = (pc.vspd << 1) & 255
	# GM: RebonackA_update.gml:143-179 spawns obj 30 (Rebonack01B) at half HP --
	# a Boss-chain Iron-Knuckle fencer that dies with the full boss ceremony, not
	# the 37f enemy poof. RebonackKnight wraps the shared IrKn brain and reroutes
	# death through boss_death_tick (see rebonack_knight.gd).
	_knuckle = RebonackKnight.make_knight()
	# :147-148 GameObject_create(.., 30, _VER = 1 + (ver == 2)): the
	# Rebonack01B row for that ver (GameObjectData_Create.gml:840-841):
	# ver 1 = BLU, atk 1, HP_IDX $11 -> dl_HP[17] = 48, XP_IDX $19 -> 300;
	# ver 2 = PUR, atk 3, HP_IDX $1B -> dl_HP[27] = 192, XP_IDX $1C -> 600
	# (GO_set_prop_values.gml:23-26; RebonackB_init2 has no quest-2 bump).
	var kver := 1 + (1 if ver == 2 else 0)
	_knuckle.set_combat("Rebonack01B", kver)
	_knuckle.solid = solid
	_knuckle.solid_w = solid_w
	_knuckle.solid_h = solid_h
	# DEFAULT-ladder tiers; set_vitals remaps them through the live ladders
	_knuckle.set_vitals(StatTables.DL_HP_DEFAULT[27 if kver == 2 else 17],
		StatTables.DL_XP_DEFAULT[28 if kver == 2 else 25])
	_knuckle.shield_idx = 2                  # :162 ShieldHB_idx = ShieldHB_IDX_HGH (IronKnuckle_init2:47)
	_knuckle.arena = director
	_knuckle.add_to_group("enemies")
	_knuckle.add_to_group("spawned")
	_knuckle.z_index = 49
	# RebonackA_update.gml:145-156: GameObject_create(xl + 24, yt, 30, ...)
	# (spawn_xl/yt = the new xl/yt, GameObject_create.gml:44-46), vspd 234,
	# hspd = ((((16 * facing_dir) & 255) ^ 255) << 1) & 255 -- a hop back
	_knuckle.place_px(xl + 24, yt)
	_knuckle.vspd = 234
	_knuckle.hspd = (((((16 * facing) & 255) ^ 255) << 1) & 255)
	# GameObject_create.gml:84-90: obj 30 is a GOB1 -> dl_gob1 slot; none free
	# -> state 0 / return -4, so RebonackA_update.gml:148's `with` body never
	# runs (no reboB). The port frees it the same way.
	if not GameObj.gm_slot_register(_knuckle, "Rebonack01B"):
		_knuckle.free()
		_knuckle = null
		return
	get_parent().add_child(_knuckle)
	GameAudio.play("_StrikeEnemy")

## RebonackA_udp:2-15 turn offsets. GML truthiness: -1 is FALSY, so
## `if (!facing_dir) _idx += 8` selects the +8 (positive) half when facing
## LEFT for the front, and `if (facing_dir)` the +8 half when facing RIGHT
## for the back. At Turn_timer 0 both read a 0 entry (idle).
func front_xoff() -> int:
	var idx := turn_timer >> 2
	if facing == -1:
		idx += 8
	return XOFF_DATA[idx & 15]


func back_xoff() -> int:
	var idx := turn_timer >> 2
	if facing == 1:
		idx += 8
	return XOFF_DATA[idx & 15]


## Rider_yoff = (g.counter1 & 16) >> 4 (RebonackA_udp:32) -- a 1px bob every
## 16 frames.
func rider_yoff() -> int:
	return (GameObj.gcounter1 & 16) >> 4


## The second and third update_EF11 of a step. The lance, the turn and the facing change
## after them, so they show on the next picture.
func _ef11() -> void:
	if stun_timer > 0:
		stun_timer -= 1
	udp()
	pal_flash()
	drawn_at = Vector2(xl, yt)


func udp() -> void:
	udp_xs = facing
	udp_front = front_xoff()
	udp_back = back_xoff()
	udp_rider = rider_yoff()
	udp_riderless = dismounted


func _draw() -> void:
	director.draw_hp_bar(self)   # boss-side HP bar (Phase 4-tail)
	var flip := udp_xs < 0
	if dismounted:
		# phase-2 riderless horse (RebonackA_draw:11-33 + udp behavior 1):
		# Back_SPRITE2 (316, empty saddle) + Front, NO rider; drawn while the
		# knight is alive-normal OR strobing (GM state stays NORMAL through the
		# 127f strobe), or in the early shower (timer >= BOSS_DEATH_FLASH_CUE 104),
		# for the first Explode_DURATION>>1 mirror frames. Phase 3 draws nothing.
		if horse_parked:
			return
		var kn_ok := _knuckle != null and is_instance_valid(_knuckle)
		if not kn_ok:
			return
		# GM reboB.state == state_NORMAL spans alive + the 127f strobe (Boss_
		# update_5 holds state NORMAL); the port strobe is dstate EXPLODE +
		# _boss_pending. reboB EXPLODE && timer >= FLASH_CUE 104 = the early
		# shower; the port shower = _boss_explo > 0 (the GM timer, 127 -> 0).
		var kn_alive_or_strobe: bool = _knuckle.dstate == GameObj.DState.NORMAL or _knuckle._boss_pending
		var body_vis: bool = kn_alive_or_strobe or _knuckle._boss_explo >= BOSS_FLASH_CUE
		if body_vis and explode_ctr < (EXPLODE_DURATION >> 1):
			_draw_horse(flip)
		return                      # his puffs: MirrorFx, over the horse
	# RebonackA_draw.gml:30-32, GM order + offsets verbatim (mounted phase 1):
	#   draw_sprite_(Rider_sprite, 0, drawX + Back_xoff, drawY + Rider_yoff, -1, xScale)
	#   draw_sprite_(Back_sprite,  0, drawX + Back_xoff, drawY, -1, xScale)
	#   draw_sprite_(Front_SPRITE, 0, drawX + Front_xoff, drawY, -1, xScale)
	# -- the RIDER is the BOTTOM layer, the horse front on top. xScale =
	# facing_dir (update_EF11 -> GO_udp_1; the udp never overrides it), so
	# flip = facing < 0. Rider = 317 / Back = 315 while mounted (behavior 0);
	# 316 (no rider) is the phase-2 branch above.
	_draw_horse(flip)


## RebonackA_draw.gml:35-53: while the knight explodes, a copy of each of his live puffs, on
## the other side of the horse: [middle, picture], the middle at x - (puff.x - knight.x),
## y - (puff.y - knight.y) (x and y, so without the puff's DRAW_YOFF).
func mirror_puffs() -> Array:
	var out := []
	if not dismounted or horse_parked or explode_ctr >= EXPLODE_DURATION \
			or _knuckle == null or not is_instance_valid(_knuckle) \
			or _knuckle._boss_explo <= 0 or get_parent() == null:
		return out
	var kn := Vector2i(_knuckle.xl, _knuckle.yt) + Vector2i(_knuckle._anchor())
	for p in get_parent().get_children():
		if p is Projectile and p.kind == "bossexplosion" and not p.is_queued_for_deletion():
			var puff := Vector2i(p.xl + 8, p.yt + 8)
			out.append([Vector2i(xl + 16, yt + 16) - (puff - kn), p.puff_tex()])
	return out


## Over the horse, in the puffs' own palette PI_MOB_ORG (other.palidx).
class MirrorFx extends Node2D:
	var b: BossRebonack
	func _draw() -> void:
		for m in b.mirror_puffs():
			Projectile.draw_puff(self, Palette.baked_mob_texture(m[1].resource_path, "ORG"),
				Vector2(m[0]) - b.position)


func _draw_horse(flip: bool) -> void:
	if not udp_riderless:
		draw_gm(_tex.get("rider"), flip, Vector2(udp_back, udp_rider))
	draw_gm(_tex.get("back2" if udp_riderless else "back"), flip, Vector2(udp_back, 0))
	draw_gm(_tex.get("front"), flip, Vector2(udp_front, 0))
