class_name CutsceneShadowBoss1
extends Node2D
## Cutscene_ShadowBoss_1 (obj 285) — the pre-fight intro in `_PalcG_36`
## (PalcG_064): camera latch at the arena, the Shadow moulding out of Link,
## the BGR blackout. Plan = notes/SB1_PREFIGHT_INTRO_PLAN.md; GM source =
## Cutscene_ShadowBoss_1_init/update.gml (+ Cutscene_ShadowBoss_init.gml:
## TK_OBJ = 146 the Triforce Keeper NPC_A, BOSS_OBJ = 35 ShadowBoss).
##
## GM ladder (Cutscene_ShadowBoss_1_update.gml):
##   PRE (:5-49)   each frame: keeper counter++/tri_can_draw=1/sub_state=1
##                 (visible, animated, NOT talkable). viewXC() >= ARENA_X
##                 (512) -> camera pinned at the arena, pc.hspd = 0; once
##                 grounded -> behavior_IDLE, xScale 1, pc_lock, cutscene on,
##                 part 1, timer 255.
##   PART 1 (:57-96) keeper flicker: visible iff timer >= 80 && (timer >= 192
##                 || timer & 1); counter += (timer >= 192) (anim frozen in
##                 the blink window). timer 0: boss pre-placed at pc.x
##                 (unseen, sub_state 0), Flash_Pal/Bgr/SpellFlash = 64,
##                 timer = 255, BackgroundColor_scene = C_MGN3 ($AD1638 BGR
##                 -> #3816AD), _Cast_Spell, part 2.
##   PART 2 (:97-121) wait the flash out, then the BLACKOUT: all-BLK1
##                 palette over the boss slot + every BGR palette (the room
##                 art + the Shadow become silhouettes on the violet sky).
##                 _Cast_Spell, music stop. part 3. After the fight
##                 Cutscene_ShadowBoss_2 brings the room's own colours back
##                 (its update.gml:41); else the next room start does (port:
##                 restore-on-free).
##   PART 3 (:122-149) at timer == 128: boss at pc.x on the ground,
##                 facing -1, vspd 252 (-4), hspd 19, drawn (sub_state 1),
##                 behavior_DAMAGE — the Shadow leaps up-right OUT of Link.
##                 updateX + updateY2(60, 4) until yb >= GROUND_Y -> snap,
##                 timer = 113, part 4.
##   PART 4 (:150-188) crouched wait (behavior_CROUCH). timer 1: battle
##                 music ("_ShadowBoss01"). timer 0: pc_lock off, boss
##                 sub_state 2 (the duel), cutscene off, SB2 spawned, self
##                 destroyed (port: SB2 is room-keyed at populate — W8
##                 convention; this node idles at DONE so the palette
##                 restore only fires on the next populate).
## Already defeated at init (Cutscene_ShadowBoss_1_init.gml:20-34): GM spawns
## SB2 at DONE and destroys itself — the port SB2 already maps the defeat key
## to Sub.DONE, so setup() just self-frees (interlock_dead).

enum Ph { PRE, P1, P2, P3, P4, DONE }

const MGN3 := "#3816AD"     # p.C_MGN3 = 11343288 = $AD1638 BGR (p_init.gml:70)
const BLK1 := "#010101"     # p.C_BLK1
const P1_TIMER := 255       # g.cutscene_timer seed (:42, :87)
const FLASH := 64           # Flash_Pal/Bgr/SpellFlash duration (:83-86)
const LEAP_CUE := 128       # _CUE (:125)
const LEAP_VSPD := 252      # -4 whole-px launch (:132)
const LEAP_HSPD := 19       # +1.1875 px/f drift (:133)
const LAND_TIMER := 113     # (:141)
const POSE_DAMAGE := 10     # behavior_DAMAGE skin column (player.gd:1087)
const POSE_CROUCH := 1      # behavior_CROUCH skin column (player.gd:1084)

var mn: Node = null                # Main
var player: Player = null
var boss: BossShadowLonk = null    # wired at the ShadowLonk01 dispatch
var phase: int = Ph.PRE
var timer := 0                     # g.cutscene_timer mirror (SB2 convention)
var flash_t := 0                   # local Flash_Bgr_timer mirror
var latched := false               # viewXC() >= ARENA_X fired
var arena_x := 512                 # `_Arena_x200` (rebound from the boss)
var interlock_dead := false        # already-defeated self-free (GE1A pattern)
var cam_x_override := -1.0         # probe seam (BossDirector convention)
var _tk: NPC = null                # the Triforce Keeper (lazy bind)
# cutscene_update runs after the object pump (g_Step.gml:162), so the keeper and the Shadow
# show on the step after what it does to them; this node ticks ahead of them in the pump
var _tk_on := false                # her sub_state 1
var _tk_counter := 0               # her counter
var _tri_show := false             # tri_can_draw=1 (pre-fight pedestal draw)
var _snap := {}                    # ShaderMaterial -> original c_to (restore)
var _mob_def := {}                 # the room's enemy palettes before the blackout
var _blacked := false


## PART 1 keeper flicker (:62-76): solid >= 192, odd-frames-only 80..191,
## hidden below 80. Parity source = g.cutscene_timer itself.
static func tk_flicker_visible(t: int) -> bool:
	return t >= 80 and (t >= 192 or (t & 1) == 1)


func setup(main_node: Node) -> void:
	mn = main_node
	player = mn.player
	z_index = 51
	if SaveGame.has_quest(CutsceneShadowBoss2.defeat_key()):
		interlock_dead = true      # init:20-34 — SB2@DONE owns the replay
		queue_free()


func tick(_player: Player) -> void:
	if mn == null or player == null or interlock_dead:
		return
	if boss != null and not is_instance_valid(boss):
		boss = null
	if timer > 0:
		timer -= 1                 # cutscene_update.gml:9-12
	if flash_t > 0:
		flash_t -= 1
	if phase != Ph.PRE and phase != Ph.DONE:
		mn.cutscene_active = true          # g.cutscene = 1 (re-asserted)
		mn.cutscene_cam_x = float(arena_x)
	_bind_tk()
	if _tk != null:
		_tk.keeper_on = _tk_on
		_tk.counter = _tk_counter
	match phase:
		Ph.PRE:
			_tick_pre()
		Ph.P1:
			_tick_p1()
		Ph.P2:
			_tick_p2()
		Ph.P3:
			_tick_p3()
		Ph.P4:
			_tick_p4()
		Ph.DONE:
			_release()
	# triforce_pal_update() every frame (:50) — the SB2 pulse cycle on
	# g.counter1 ((counter1 >> 2) & 3)
	material = CutsceneShadowBoss2.tri_mat(GameObj.gcounter1)
	queue_redraw()


## PRE (:5-49): keeper presence + the camera latch + the grounded start.
func _tick_pre() -> void:
	if boss != null:
		arena_x = int(boss.director.arena_x)
		if boss.director.arena_w == 0:
			boss.director.prepare_arena(boss)   # GROUND_Y (ShadowBoss_init2:4-5)
	if _tk != null:
		_tk_on = true              # sub_state = 1 (drawn, animated)
		_tk_counter = (_tk_counter + 1) & 255
		_tri_show = SaveGame.quest_num == 1   # tri_can_draw = 1 (:14-17)
	var cx := cam_x_override
	if cx < 0 and mn != null and "player" in mn and mn.player != null:
		cx = float(GmView.xc())        # viewXC() (Cutscene_ShadowBoss_1_update.gml:25)
	if not latched and cx >= 0 and cx >= float(arena_x):
		latched = true             # viewXC() >= ARENA_X (:25)
	if not latched:
		return
	mn.cutscene_cam_x = float(arena_x)     # set_camera_xy re-latch (:27-29)
	player.hspd = 0                        # (:30)
	if player.ogr == 0:                    # !global.pc.ogr (:31)
		if player.live:
			player.solid_clip_correction(0)    # (:35)
		player.behavior = Player.Behavior.IDLE
		player.x_scale = 1                 # xScale = 1 (:37)
		player.pc_lock = true              # g.pc_lock = 16777215 (:39)
		mn.cutscene_active = true          # (:40-42)
		timer = P1_TIMER
		_tk_counter = (_tk_counter + 1) & 255      # part 1 runs on this step already
		phase = Ph.P1


## PART 1 (:57-96): the keeper blinks out, then the moulding flash arms.
func _tick_p1() -> void:
	if _tk != null:
		var vis := tk_flicker_visible(timer)
		_tk_on = vis
		_tri_show = vis and SaveGame.quest_num == 1   # tri_can_draw rides the flicker (:69-72)
		if timer >= 192:
			_tk_counter = (_tk_counter + 1) & 255      # frozen while she blinks (:68)
	if timer > 0:
		return
	_place_boss_at_pc()            # (:79-82) — still unseen (sub_state 0)
	mn.screen_flash(FLASH)         # Flash_Pal/Flash_Bgr = 64 (:83-85)
	player.spell_flash_timer = FLASH
	flash_t = FLASH
	timer = P1_TIMER               # (:87)
	# BackgroundColor_scene = C_MGN3 (:88): the override is the flash RESTORE
	# target, so the 64f flash plays out and lands ON the violet — and any
	# mid-duel cast flash restores it again (GM-exact ordering).
	mn.backdrop_override = MGN3
	mn.backdrop_color = Color(MGN3)   # BackgroundColor_scene: shows when the flash ends
	mn.backdrop_override_room = "_PalcG_36"
	GameAudio.play("_Cast_Spell", self)    # (:89)
	_tk_on = false                 # sub_state = 0 for good (:90-93)
	_tri_show = false
	phase = Ph.P2


## PART 2 (:97-121): flash out -> the blackout + music stop.
func _tick_p2() -> void:
	if flash_t >= 1:               # if (p.Flash_Bgr_timer >= 1) break (:98)
		return
	_blackout()
	GameAudio.play("_Cast_Spell", self)    # (:116)
	mn.stop_music()                # audio_stop_sound + intr/body = 0 (:117-119)
	phase = Ph.P3


## PART 3 (:122-149): the Shadow moulds out of Link and leaps.
func _tick_p3() -> void:
	if boss == null or timer > LEAP_CUE:
		return
	boss.visible = timer < LEAP_CUE
	boss.drawn_at = Vector2(boss.xl, boss.yt)      # ShadowBoss_update.gml:19-22 came first
	if timer == LEAP_CUE:          # (:128-136)
		_place_boss_at_pc()
		boss.facing = -1           # facing_dir = -1
		boss.vspd = LEAP_VSPD
		boss.vspd_grav = 0
		boss.hspd = LEAP_HSPD
		boss.cs_pose = POSE_DAMAGE # behavior = behavior_DAMAGE (:146)
	boss.step_x_44()               # updateX (:137)
	boss.update_y2(60, 4)          # updateY2(GRAV_ADD, TERMINAL_VELOCITY) (:138)
	var gy := _ground_y()
	if boss.yt + BossShadowLonk.HH >= gy:  # yb >= GROUND_Y (:139)
		timer = LAND_TIMER         # (:141)
		boss.yt = gy - BossShadowLonk.HH   # set_xy(x, GROUND_Y - hh_) (:143)
		phase = Ph.P4
	boss.queue_redraw()


## PART 4 (:150-188): crouched wait -> battle music -> release to the duel.
func _tick_p4() -> void:
	if boss == null:
		return
	if timer > 0:
		boss.cs_pose = POSE_CROUCH # behavior = behavior_CROUCH (:155)
		boss.queue_redraw()
	if timer == 1:
		mn._play_music(boss.director.battle_theme)   # Boss_play_battle_music (:159-165)
	if timer > 0:
		return
	player.pc_lock = false         # g.pc_lock = 0 (:168)
	boss.director.view_locked = true       # view_lock_boss persists (:28-29)
	mn.cutscene_active = false     # g.cutscene = 0 (:173-174)
	mn.cutscene_cam_x = float(arena_x)     # the pin hands off to _boss_pin_node
	phase = Ph.DONE


## sub_state 1 -> 2, the duel (:169-172). It is set after the object pump, so he still crouches
## on that step and fights from the next one.
func _release() -> void:
	if boss == null or not boss.cutscene_wait:
		return
	boss.cutscene_wait = false
	boss.cs_pose = -1
	boss.director.st = BossDirector.St.DUEL


## GM set_xy(id, global.pc.x, GROUND_Y - hh_) (:81, :130): centre on Link,
## feet on the arena ground.
func _place_boss_at_pc() -> void:
	if boss == null:
		return
	boss.xl = player.xl + (Player.WW >> 1) - (BossShadowLonk.WW >> 1)
	boss.yt = _ground_y() - BossShadowLonk.HH
	boss.position = Vector2(boss.xl, boss.yt)


func _ground_y() -> int:
	if boss != null and boss.director.arena_w > 0:
		return boss.director.ground_y + 24   # port convention = GM GROUND_Y
	return player.yt + player.hh()


## Lazy keeper bind (the SB2 _hide_tk_npc pattern) + the GM talk lockout
## (sub_state forced 1 = never NPC_1_update while SB1 lives).
func _bind_tk() -> void:
	if _tk != null or not is_inside_tree():
		return
	for e in get_tree().get_nodes_in_group("enemies"):
		if e is NPC:
			_take_tk(e)
			return


func _take_tk(keeper: NPC) -> void:
	_tk = keeper
	_tk.talk_blocked = true
	if SaveGame.quest_num >= 2:                 # Cutscene_ShadowBoss_1_update.gml:9-12
		_tk.xl = _tk.home_x - 16
		_tk.position.x = _tk.xl


# ---- the BGR blackout (:102-115) --------------------------------------------
## build_pal(C_BLK1 x8) over the boss palette slot + every BGR palette. Port:
## black the c_to of every scene ShaderMaterial (tile layers + the bgr1..4
## metas) and the room's RED palette, his palidx_def (the BLU stun strobe
## stays — GM never blacks PI_MOB_BLU).
func _blackout() -> void:
	if _blacked:
		return
	_blacked = true
	var cur = mn.get("current") if "current" in mn else null
	if cur != null:
		var mats := {}
		_collect_mats(cur, mats)
		for key in ["bgr1_material", "bgr2_material", "bgr3_material", "bgr4_material"]:
			var m = cur.get_meta(key) if cur.has_meta(key) else null
			if m is ShaderMaterial:
				mats[m] = true
		for m in mats:
			_black_material(m)
	_mob_def = Palette.room_mob.duplicate(true)
	Palette.change_room_mob("RED" if boss != null else "PUR", [BLK1, BLK1, BLK1, BLK1])


## change_pal(p.pal_rm_def), Cutscene_ShadowBoss_2_update.gml:41: the room as it was before.
func end_blackout() -> void:
	if not _blacked:
		return
	_restore_materials()
	Palette.set_room_mob(_mob_def)


func _collect_mats(node: Node, mats: Dictionary) -> void:
	for c in node.get_children():
		if c is CanvasItem:
			var m = (c as CanvasItem).material
			if m is ShaderMaterial and m.get_shader_parameter("c_to") != null:
				mats[m] = true
		_collect_mats(c, mats)


func _black_material(m: ShaderMaterial) -> void:
	var to = m.get_shader_parameter("c_to")
	if not (to is PackedColorArray) or _snap.has(m):
		return
	_snap[m] = (to as PackedColorArray).duplicate()
	var blk := to as PackedColorArray
	for i in blk.size():
		if blk[i].a > 0.0:
			blk[i] = Color(BLK1)
	m.set_shader_parameter("c_to", blk)


func _restore_materials() -> void:
	for m in _snap:
		if is_instance_valid(m):
			m.set_shader_parameter("c_to", _snap[m])
	_snap.clear()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_restore_materials()


## The pre-fight pedestal triforce (tri_can_draw = 1, NPC_A_udp:19-26 +
## NPC_A_draw): centre = keeper centre + (-24, -1), a pixel lower like all she draws
## (DRAW_YOFF 1), art origin (8,8), palette
## pulsed by the node material set in tick (triforce_pal_update).
func _draw() -> void:
	if not _tri_show or _tk == null or not is_instance_valid(_tk):
		return
	CutsceneShadowBoss2._load_static()
	var t: Texture2D = CutsceneShadowBoss2._tri_tex
	if t == null:
		return
	draw_texture(t, Vector2(_tk.xl + 8 - 24 - 8, _tk.yt + 16 - 8))
