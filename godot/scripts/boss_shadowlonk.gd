class_name BossShadowLonk
extends GameObj
## Shadow Lonk — the mirror duel, ShadowBoss_update.gml with _update_1/_1a/_2.
## Dark Link with PC-style physics (whole-pixel vertical, 4.4 horizontal), drawn
## from the SAME skin atlas as the player in a dark palette. He always faces the
## PC, closes in to two 16 px steps, then stabs, backs off or blocks; his guard
## height mirrors the Down key (attack at the height the PC is not guarding),
## and he answers an Attack/Jump press with a hop.

const WW := 16
const HH := 32
const MOD_SHADOWBOSS_ADJ1 := true   # init_mod_control_props.gml:194-195 (ships 1)

var facing := -1                    # GM xScale (init2 :15-18)
var x_scale_prev := -1
var x_prev := 0                     # GM centre x at the start of the update
var dead := false
var behavior: int = Player.Behavior.WALK1   # GM behavior id 0 (init2:6)
var attack_phase := 0               # 0 none, 1 draw back, 2 stab, 3 draw back
var walk_frame := 0
var down_held := 0                  # guard / stab height: 1 = crouched
var is_blocking_attack := false
var hspd_dir_next := -1
var timer1 := 0                     # attack phase clock
var timer2 := 0                     # frames left walking along hspd_dir_next
var timer3 := 0                     # re-hit lockout (56)
var _spawn_yt := 0
var _ground_y := -1                 # GM GROUND_Y, resolved on first use

# ---- stun / death fall (residue R1 item 5) ----------------------------------
## g.boss_stun_timer (g_Create:1842, decremented once per gameplay frame,
## update_game_timers.gml:30-32). A sword body-hit sets 24 (hp left) or 255
## (the killing hit -> the death FALL, ShadowBoss_update.gml:229-249). While it
## runs: PC DAMAGE pose, ShadowBoss_update_1 physics only (face the pc, updateX,
## updateY2(60,4) with NO ground collision -- init2:24-25), and the palette
## strobes PI_MOB_BLU <-> default every 2 frames (ShadowBoss_udp.gml:9-16).
## The 255 fall repeats _PC_Damage while (t & 143) == 128 and ends the fight
## silently once yt >= max(256, rm_h) (update:31-46): NO explosion ceremony,
## no music stop, no XP -- the post-fight cutscene owns what follows.
var stun_t := 0

# ---- SB1 pre-fight cutscene seams (SB1_PREFIGHT_INTRO_PLAN) -----------------
## GM sub_state: the boss spawns at 0 (inert, unseen — ShadowBoss_update.gml
## :16-19) and Cutscene_ShadowBoss_1 walks it 0->1 (drawn, cutscene-driven)
## ->2 (the duel). `cutscene_wait` = sub_state < 2: tick() holds before
## frame_gate; the cutscene drives position/pose directly. `cs_pose` is the
## skin column the cutscene poses the draw with (DAMAGE 10 flight / CROUCH 1
## wait); -1 = his own `behavior`.
var cutscene_wait := false
var cs_pose := -1

## Hard: the phases of the fight; null in Normal.
var phases: ShadowPhases = null


## Shared boss frame (BOSS_CHAIN_PLAN): WAITING/SEALING/INTRO/DUEL.
var director := BossDirector.new()


func _init() -> void:
	director.gates_enabled = false     # excluded (objects 34/35/36)
	# ShadowBoss_init2.gml:31-39: battle music _ShadowBoss01 on quest 1,
	# _ShadowBoss02 on quest 2 (the boss's ONLY quest branch). Played by the
	# director's seal via Boss_play_battle_music (music.json row has the
	# darklink Intro+Body pair; main._play_music chains them).
	director.battle_theme = "_ShadowBoss02" if SaveGame.quest_num > 1 else "_ShadowBoss01"
	cs_top = [Vector2i(4, 0), Vector2i(12, 0)]
	cs_btm = [Vector2i(4, 32), Vector2i(12, 32)]
	cs_rgt = [Vector2i(15, 6), Vector2i(15, 26)]
	cs_lft = [Vector2i(1, 6), Vector2i(1, 26)]
	oneway_uses_vsub = false
	ogr = 0                            # ShadowBoss_init2.gml:23
	# hp = dl_HP_DEFAULT[6] = 8 (ShadowBoss_init2.gml:13-14 + init_data_hp.gml
	# row 6); each sword body-hit takes exactly ONE point (`hp--`,
	# ShadowBoss_update.gml:231) -- an 8-hit duel, never sword_power-scaled.
	# XP 0: the GM defeat path (state 0 after the fall) never awards any.
	# DEFAULT lane: the duel is rando-immune (HP rando never touches it).
	set_vitals_default(8, 0)
	is_boss = true
	pal_override = "RED"               # ShadowBoss_init2.gml:3, after the PUR of his data row
	material = Player.make_palette_material()
	apply_mob_palette("RED")


## `palidx` = one of the room's enemy palettes as it is now: his own RED one is all black from
## the opening scene on (Cutscene_ShadowBoss_1_update.gml:102-108). A palette has eight
## colours, W R B G Y M K C; the last four of these are -2 (p_init.gml:767-772), which
## build_pal.gml:77-106 makes the first four again: Y = W, M = R, K = B, C = G.
func apply_mob_palette(idx: String, _dungeon := false) -> void:
	var pal := Palette.mob_colors(idx, GameObj.dungeon_scene) if idx != "BLACK" else ShadowPhases.BLACK
	if pal.size() < 4:
		return
	var to := PackedColorArray()
	for i in 8:
		to.append(Color(str(pal[i & 3])))
	(material as ShaderMaterial).set_shader_parameter("c_to", to)


## ShadowBoss_udp.gml:9-16: PI_MOB_BLU in two of four frames of the stun, else his own.
func _udp_palette() -> void:
	var idx := "BLU" if (stun_t >> 1) & 1 else "RED"
	apply_mob_palette(idx if phases == null else phases.palette(idx))


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	_spawn_yt = py
	x_prev = xl + (WW >> 1)
	position = Vector2(xl, yt)


func tick(player: Player) -> void:
	if dead:
		return
	x_scale_prev = facing              # ShadowBoss_update.gml:1-2
	x_prev = xl + (WW >> 1)
	if timer1 > 0:                     # :4-15
		timer1 -= 1
	if timer2 > 0:
		timer2 -= 1
	if timer3 > 0:
		timer3 -= 1
	# SB1 owns the start (GM sub_state 0/1): no frame_gate, no seal, no AI —
	# the cutscene moves/poses the body and releases at part 4 end.
	if cutscene_wait or (phases != null and phases.casting()):
		ogr = 2                        # Cutscene_ShadowBoss_1_update.gml:135
		_udp_palette()
		position = Vector2(xl, yt)
		queue_redraw()
		return
	if not director.frame_gate(self, player):
		vitals_tick()
		position = Vector2(xl, yt)
		queue_redraw()
		return
	vitals_tick()

	if player != null and (player.attack_phase == 0 or player.attack_phase == 4
			or (player.attack_phase == 3 and not _pc_blade_live(player))):   # :27-30
		is_blocking_attack = false

	# g.boss_stun_timer runs down in update_game_timers, ahead of the object
	# pump (g_Step.gml:79): the frame it reaches 0 is already an AI frame
	if stun_t > 0:
		stun_t -= 1
	_udp_palette()
	if stun_t > 0:
		_tick_stunned(player)
	else:
		_tick_duel(player)
	position = Vector2(xl, yt)
	drawn_at = position                    # ShadowBoss_udp runs last (ShadowBoss_update_1)
	queue_redraw()


## The stunned / dying branch (ShadowBoss_update.gml:31-46): DAMAGE pose,
## ShadowBoss_update_1 physics with no landing test, so the death launch falls
## through the floor and off the room.
func _tick_stunned(player: Player) -> void:
	if (stun_t & 143) == 128:
		GameAudio.play("_PC_Damage")       # repeats while t >= 128 (:33-36)
	behavior = Player.Behavior.DAMAGE
	_update_1(player)
	if yt >= maxi(256, solid_h << 3):
		# defeated: GOB_update_data_defeated + state 0 (:39-44) -- silent,
		# no explosion, no XP; the gate-less arena needs no ceremony
		dead = true
		if spawn_idx >= 0 and get_parent() != null \
				and get_parent().has_method("record_kill"):
			get_parent().record_kill(spawn_idx, respawn_type, persist_room)
		queue_free()


## The duel branch (ShadowBoss_update.gml:47-279). `player` is null only in
## detached physics probes: the body then just falls and lands.
func _tick_duel(player: Player) -> void:
	if player != null:
		_think(player)
	if timer2 > 0:                                     # :120-127
		hspd = (20 * hspd_dir_next) & 255
	elif ogr == 0:
		hspd = 0
	_update_1(player)
	_land_and_pose(player)
	if player != null:
		_collide(player)


## :49-119 — the decisions, taken on the ground only. _DIST counts 16 px steps
## between the centres.
func _think(player: Player) -> void:
	var x := xl + (WW >> 1)
	var pcx := player.xl + (Player.WW >> 1)
	var dist := (absi(pcx - x) + 3 + (1 if pcx <= x else 0)) >> 4
	if dist >= 6:
		down_held = 0
		return
	if ogr != 0:
		return
	if dist >= 2:
		if GameObj.gcounter1 & 192:                    # :114-118 close in
			hspd_dir_next = _dir_to_pc(player)
			timer2 = 2
		return
	var d_held := 1 if player.down_held() else 0
	# Input.pressedC = Attack | Jump pressed this frame (Input_update2c.gml:44-55)
	var pressed_c := (GameInput.pressed & (GameInput.A | GameInput.B)) != 0
	if pressed_c:
		down_held = d_held
	if _jump_roll(pcx, x, pressed_c):                  # :64-69
		vspd_grav = 0
		attack_phase = 0
		_update_1a()
	elif (GmRandom.byte(3) & 3) == 0:                  # :70-74 back off
		hspd_dir_next = -_dir_to_pc(player)
		timer2 = 16
	elif _block_roll(player):                          # :77-93
		is_blocking_attack = true
		down_held = d_held
	elif yt >= player.yt and (attack_phase == 0 or attack_phase == 3):   # :94-111
		attack_phase = 1
		hspd = 0
		timer1 = 16
		down_held = d_held if is_blocking_attack else d_held ^ 1
		GameAudio.play("_Stab")


## :77-89 — mod_ShadowBoss_ADJ1 (ships 1, init_mod_control_props.gml:195): with
## the SWORD item (f.items & 32768) he matches a live PC attack 50 % of the
## time, 30 % (round(50 * 0.6)) from inside his own attack. The roll is drawn
## only when both conditions hold.
func _block_roll(player: Player) -> bool:
	if not MOD_SHADOWBOSS_ADJ1 or (Player.items & 32768) == 0 or is_blocking_attack:
		return false
	var chance := 30 if (attack_phase == 1 or attack_phase == 2) else 50
	var pc_attacks := player.attack_phase == 1 or player.attack_phase == 2 \
		or (player.attack_phase == 3 and _pc_blade_live(player))
	return pc_attacks and GmEngineRng.irandom(99) < chance


## :129-197 — landing on GROUND_Y, the pose, and the attack phase clock
## (1 draw back 16, 2 stab 8, 3 draw back 8).
func _land_and_pose(player: Player) -> void:
	var ground_yt := _arena_ground_y() - HH
	if yt >= ground_yt:
		vspd = 0
		ogr = 0
		yt = ground_yt
		if hspd != 0:
			# walking backwards swaps the two outer frames (:136-139)
			var f := walk_frame
			if byte_dir(hspd) != facing and (walk_frame & 1) == 0:
				f = walk_frame ^ 2
			behavior = Player.Behavior.WALK1 + f
			if (GameObj.gcounter1 & 3) == 0:
				walk_frame = walk_frame + 1 if walk_frame < 2 else 0
		else:
			behavior = Player.Behavior.CROUCH if down_held else Player.Behavior.IDLE
	else:
		down_held = 1 if player != null and player.down_held() else 0
		behavior = Player.Behavior.WALK3 if vspd < 128 else Player.Behavior.CROUCH
	if attack_phase == 0:
		return
	if timer1 > 0 or attack_phase != 3:
		# GM behavior ids run DRAWBACK, STAB_STAND, CROUCH, STAB_CROUCH
		# (PC_init.gml:22-25): DRAWBACK + (phase == 2) + 2 * down_held
		if attack_phase == 2:
			behavior = Player.Behavior.STAB_CROUCH if down_held else Player.Behavior.STAB_STAND
		else:
			behavior = Player.Behavior.CROUCH if down_held else Player.Behavior.DRAWBACK
	if timer1 == 0:
		attack_phase = (attack_phase + 1) & 3
		if attack_phase != 0:
			timer1 = 8


## :199-279 — both blades, both shields, the body touch. The blades only meet
## with both fighters on the ground and no re-hit lockout (timer3).
func _collide(player: Player) -> void:
	if ogr == 0 and player.ogr == 0 and timer3 == 0:
		var pc_blade := player.sword_box()
		var pc_live := pc_blade.size.x > 0
		var blade := sword_rect()
		if pc_live and (pc_blade.intersects(shield_rect()) or (phases != null and phases.guarded()
				and pc_blade.intersects(body_box()))):
			_update_2(player)
		elif pc_live and pc_blade.intersects(body_box()):
			# :231-248 hp-- (never sword-power scaled), stun 24 / 255 (the
			# death fall), knocked away, _PC_Damage. The strobe IS the hit
			# feedback.
			cur_hp = cur_hp - 1 if phases == null else phases.blow(cur_hp)
			stun_t = 24 if cur_hp > 0 else 255
			if cur_hp > 0:
				timer3 = 56
			hspd = (10 * -_dir_to_pc(player)) & 255
			vspd = 253
			ogr = 2
			attack_phase = 0
			GameAudio.play("_PC_Damage")
		elif blade.size.x > 0:
			if blade.intersects(player.shield_box()):
				_update_2(player)
			elif blade.intersects(player.body_box()):
				_hurt_pc(player)
	# GOB_body_collide_pc_body_1a: his parity frame, x on screen for both. The
	# placement sprite is 32x32 (spr 539) around the same centre.
	var o := GmView.ocs(xl + (WW >> 1), yt + (HH >> 1), 32, 32)
	var pc_o := GmView.ocs(player.xl + (Player.WW >> 1), player.yt + (Player.HH >> 1),
		Player.WW, Player.HH)
	if SpinTrap.can_collide_this_frame(update_idx) and GmView.ocs_h2(o) and not (pc_o & 4) \
			and body_box().intersects(player.body_box()):
		_hurt_pc(player)


## enemy_collide_pc_body.gml -> PC_take_damage(id). The doubled boss launch of
## GOB_sword_collision_1a.gml:8-16 is for children of object 25, not for him.
func _hurt_pc(player: Player) -> void:
	player.take_damage_from(xl + (WW >> 1), false, attack_level, -1, self)


## ShadowBoss_update_1.gml: face the PC, hop back in when a view edge is
## reached on the ground, move (never further out), fall.
func _update_1(player: Player) -> void:
	if player != null:
		facing = _dir_to_pc(player)
	var x := xl + (WW >> 1)
	var o := 0
	if x - 8 < GmView.xl:
		o |= 8
	if x + 8 >= GmView.xr():
		o |= 1
	if o != 0 and ogr == 0:
		GmRandom.byte(2)                   # sizes the register if it is unused
		GmRandom._b[2] = 3                 # ds_list_set(g.dl_RandomOG, 2, 3) (:13)
		_update_1a()
	var hspd_dir_bit := 2 if (hspd & 128) else 1
	if o == 0 or (o >> 3) + 1 != hspd_dir_bit:
		step_x_44()
	update_y2(60, 4)                       # GRAV_ADD, TERMINAL_VELOCITY (init2:24-25)


## ShadowBoss_update_1a.gml: hop toward the arena side he is not on when
## dl_RandomOG[2]&3 (232 = -1.5 px/f, 24 = +1.5), else straight up; vspd 252.
func _update_1a() -> void:
	if GmRandom.byte(2) & 3:
		hspd = 232 if (xl + (WW >> 1)) >= director.arena_x else 24
	else:
		hspd = 0
	vspd = 252
	ogr = 1
	down_held = 0


## ShadowBoss_update_2.gml: blade on shield. pushback_pc_and_go(id): control1
## 24 (Pushback_DURATION), pushback_pc(x, 4); its GO half writes hspd_pushback,
## which his update never reads.
func _update_2(player: Player) -> void:
	player.control1_timer = 24
	player.pushback(xl + (WW >> 1), 4)
	hspd = player.hspd ^ 255
	GameAudio.play("_StrikeSolid")


## ShadowBoss_update.gml:48-50,56-58,64: the launch test.
static func _jump_roll(pc_x: int, shadow_x: int, pressed_c: bool) -> bool:
	var d := (absi(pc_x - shadow_x) + 3 + (1 if pc_x <= shadow_x else 0)) >> 4
	return d < 2 and pressed_c and (GmRandom.byte(1) & 7) == 0


## dir_to_pc_.gml: centre against centre, -1 when level.
func _dir_to_pc(player: Player) -> int:
	return 1 if (xl + (WW >> 1)) < player.xl + (Player.WW >> 1) else -1


## global.pc.SwordHB_collidable
func _pc_blade_live(player: Player) -> bool:
	return player.sword_box().size.x > 0


## ShadowBoss_init2.gml:4-5: GROUND_Y = get_ground_y(arena_x, rm_h - 24, 1,
## spawn_yt + hh), once at creation.
func _arena_ground_y() -> int:
	if _ground_y < 0:
		_ground_y = GameObj.get_ground_y(solid, solid_w, solid_h, director.arena_x,
			(solid_h << 3) - 24, 1, _spawn_yt + HH)
	return _ground_y


# ---- boxes. GM x = xl + 8 here; GM's own xl is x - 16 (32 px placement), so
# the table x offsets sit 8 px left of this 16 px wide body's xl.

## BodyHB row 9 (combat.json): 5x30 on the centre line.
func body_box() -> Rect2:
	var r: Array = CombatData.body_hb(9)
	return Rect2(xl - 8 + int(r[0]), yt + int(r[1]), int(r[2]), int(r[3]))


## ShieldHB row 9 crouched / 10 standing (ShadowBoss_init2.gml:41-42) with the
## view-edge quirks of ShadowBoss_update.gml:203-224.
func shield_rect() -> Rect2:
	var r: Array = CombatData.shield_hb(9 if down_held else 10)
	var x := xl + (WW >> 1)
	var xoff := int(r[0]) if facing > 0 else int(r[1])
	var yoff := int(r[2])
	if facing > 0:
		yoff += 1 if x + 8 >= GmView.xr() else 0
	else:
		yoff += 1 if x != GmView.xl else 0
	xoff += 1 if x >= GmView.xl - 8 and x <= GmView.xl - 1 else 0
	return Rect2(xl - 8 + xoff, yt + yoff, int(r[3]), int(r[4]))


## SwordHB of a stab pose (PC_update_SwordHB_xy.gml + ShadowBoss_update.gml
## :250-264): 15x3 (14+HB_ADJ_W x 2+HB_ADJ_H), 8 px off the centre along
## x_scale_prev, 3 px under the pose base (yt, or yt + 16 crouched); +2 px
## under the OG x-offset bug (qual_SwordHB_xoff_bug.gml, mod_fix 0). Zero-size
## when not stabbing or when the blade root is outside the view.
func sword_rect() -> Rect2:
	var y_base := 0
	match behavior:
		Player.Behavior.STAB_STAND: y_base = 0
		Player.Behavior.STAB_CROUCH: y_base = 16
		_: return Rect2()
	var x := xl + (WW >> 1)
	var root := x - 16 + 4 + 20 * facing                # xl + _xOff
	if root < GmView.xl or root > GmView.xr() - 1:
		return Rect2()
	var xoff := 8 * x_scale_prev + 7 * x_scale_prev - 7
	if x_scale_prev > 0 and (x_prev & 255) < 24:
		xoff += 2
	return Rect2(x + xoff, yt + y_base + 3, 15, 3)


## The skin Link wears (draw_pc_skin.gml: Skin_image of global.pc).
func sheet() -> Texture2D:
	return PCSkins.texture()


## ShadowBoss_draw.gml is one call -- draw_pc_skin(drawX, drawY, xScale, yScale,
## behavior_at_udp, 0, 1, 1, palidx): the PC's own composite in his palette,
## posed by his behavior, with shield 1, sword 1 and no costume. Structural copy of Player._draw: same
## dst Rect2(-24,-16,64,64), same layer rows [shield, body, sword], same
## mirror pivot (local x=8), same behavior -> column table.
func _draw() -> void:
	director.draw_hp_bar(self)   # boss-side HP bar (Phase 4-tail)
	var skin := sheet()
	if skin == null:
		draw_rect(Rect2(0, 0, WW, HH), Color(0.1, 0.1, 0.1))
		return
	var col: int = Player.BEHAVIOR_COL.get(behavior, 0)
	if cs_pose >= 0:
		col = cs_pose      # SB1 cutscene pose (behavior_DAMAGE / behavior_CROUCH)
	if facing < 0:
		draw_set_transform(Vector2(16, 0), 0.0, Vector2(-1, 1))
	var dst := Rect2(-24, -16 + draw_y, 64, 64)
	for row in PCSkins.rows_for(0):  # shield/body/sword layers
		draw_texture_rect_region(skin, dst, Rect2(col * 64, row * 64, 64, 64))
	if facing < 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
