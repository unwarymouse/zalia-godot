class_name BossBarba
extends Node2D
## Barba (Palace 6 lava dragon) — from Barba_update: hides beneath the lava,
## rises from a pit (an inner pit while it holds Attack1 tokens, an outer one
## without), breathes fire, sinks and repeats. Head-only weak point.
## GM model (Barba_init2.gml / Barba_update.gml): the instance centre (pit_x,
## y) moves VERTICALLY in integer steps — hidden at yt = YT_HIDE, rises 3 px/f,
## bobs 1 px every 2nd frame while attacking, descends 2 px/f. The pits are
## dg_PITS [xl, w] rows from find_clm_solid runs along one row.

enum { HIDE, RISE, ATTACK, SINK, ATTACK3 }

const SEG_H := 16
const SEG_COUNT := 8   # Segment_COUNT (Barba_init2.gml:38)
## hh_ of the placement sprite spr_Barba_Placement 16x16 (init_vars_go_1a.gml:
## 10 hh_ = hh >> 1): GM y = yt + 8.
const HH_ := 8
const ATTACK1_DURATION3 := 96  # Barba_init2.gml:29
## Barba_init2.gml:22-27: DURATION1 16; DURATION2 = 16<<2 = 64 = CUE1, then
## 64 + 64 + 16 + 16 = 160.
const ATTACK1_DURATION1 := 16
const ATTACK1_CUE1 := 64
const ATTACK1_DURATION2 := 160
## dg_PROJ_SPEED, mod_Barba_Aim = 1 (init_mod_control_props.gml:189) branch
## (Barba_init2.gml:86-92): columns of (hspd, vspd) in 4.4 >> 2.
const PROJ_HSPD := [0x06, 0x09, 0x0C, 0x0F, 0x11, 0x12, 0x13, 0x13, 0x14, 0x15, 0x16, 0x17]
const PROJ_VSPD := [0x12, 0x11, 0x0F, 0x0D, 0x0B, 0x0A, 0x09, 0x07, 0x06, 0x06, 0x05, 0x04]

var state: int = HIDE
var timer := 0         # init_vars_go_1a.gml: timer = 0 (no Barba init override)
var pit_x := 0         # GM x: the rise column (Barba_update.gml:53 set_xy(_X, y))
var lava_y := 0        # Liquid_YT (Barba_init2.gml:72-84)
var y := 0             # GM y = the head centre (yt + HH_)
var yt_hide := 0       # YT_HIDE = viewYB() + 8 (Barba_init2.gml:15)
var attack1_y := 0     # Attack1_Y = ((viewYC()>>8)<<8) + 144 (Barba_init2.gml:29)
var pit_idx := 0       # Pit_idx (Barba_init2.gml:62)
var bounce_y_dir := 1  # BounceAttack_y_dir (Barba_init2.gml:37; update:43 choose)
var facing := -1
# Barba_udp.gml and update_draw_xy: what he is drawn with, taken in the middle of his step
var udp_x := 0                 # drawX, drawY
var udp_y := 0
var udp_xs := -1               # xScale
var udp_head := "head"
var udp_xoff := PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0])      # dl_xoff
var dead := false
## dg_PITS rows: Vector2i(xl px, w px) (Barba_init2.gml:63-71)
var pits: Array[Vector2i] = []
var from_floor := false          # Hard, Shadow Link's room: `lava_y` is a floor, which no liquid tile covers

## Attacks_VER-3 volley (#205 S2, Barba_update.gml:173-258 — Attacks_VER = 3
## UNCONDITIONALLY, Barba_init2:21): one Attack1 token spent per emergence;
## GM's `!Attacks_VER == 3` precedence quirk (:165) means the ATTACK-end
## refresh NEVER fires, so tokens refresh ONLY after the volley (:233). At 0
## tokens the sunken boss erupts Flame2-ver-2 geysers from random pits.
## Quest-2 bumps: +3 volley tokens (:247), +8 retimer frames (:227).
var attack1_tokens := 0        # Barba_refresh_Attack1_tokens: 4 + irandom(2)-1
var a3_tokens := 0
var a3_timer := 0

var solid_w := 0
var solid_h := 0
var solid: PackedInt32Array = PackedInt32Array()
const ATTACK_LEVEL := 6        # Barba01 atk 6 (combat.json / GameObjectData_Create data_go_prop2)
# GObjData Barba01: HP_IDX 27 -> dl_HP[27] = 192. QUEST 2 (Barba_init2.gml:
# 159-166): HP_IDX += 2 -> dl_HP[29] = 248. Both ladders are read live (randomized files).
var max_hp := Balance.value("Barba01", 1, "hp", StatTables.hp_for(29 if SaveGame.quest_num > 1 else 27))
var cur_hp := max_hp
# react_proj 0xFF00 (combat.json Barba01 = 65280): the >>8 CLANK byte, low byte 0
# -> the PC sword beam disintegrates off Barba (GOB_body_collide_pc_proj) but never
# damages it; only the sword head-hit wounds it. PlayerBeam reads this + beam_rects.
var react_proj := 0xFF00
var _latch := false              # cs & 32, one wound per swing
var _touching := false           # cs & 16
var update_idx := 0
var stun_timer := 0
# director fields (BossDirector reads xl/yt/solid/solid_w/solid_h/position)
var xl := 0
var yt := 0
var is_boss := true
var director := BossDirector.new()

static var _tex := {}


## Barba_init2.gml (init-time geometry). `director.arena_x` must already hold
## the row's _Arena_x (Boss_init_2.gml:3-6; fallback g.rm_w_, :1); GmView
## must hold the room (viewYB/viewYC + the find_rc_solid camera grid).
func setup_pits(liquid: PackedInt32Array, w: int, h: int) -> void:
	solid_w = w
	solid_h = h
	xl = int(position.x)
	yt = int(position.y)
	if director.arena_x < 0:
		director.arena_x = (w << 3) >> 1   # no _Arena_x prop: g.rm_w_ (Boss_init_2.gml:1)
	director.gates_enabled = true       # object != 34/36 -> the arena seals
	director.start_timer = 255          # Boss_update_start Barba intro (:20)
	# Barba_init2.gml:1 Boss_init_2 -> the arena (GM computes it at init2)
	if solid.size() >= w * h and w > 0:
		director.prepare_arena(self)
	# :15-16 YT_HIDE = viewYB() + 8; set_xlyt(id, xl, YT_HIDE)
	yt_hide = GmView.yb() + 8
	y = yt_hide + HH_
	attack1_y = ((GmView.yc() >> 8) << 8) + 144             # :29
	# :46-61 pit scan along _ROW (:49) = ((((viewYC>>8)+1)<<8)-24)>>3 from the
	# column left of arena_xl: find_clm_solid(0, ..) = the next NON-solid
	# cell (pit start; a miss returns the start -> stop), find_clm_solid(1,
	# ..) = the next solid cell (pit end; miss -> start+1). Each pit is one
	# hex_str pair (xl, w) in columns; :63-71 unpack them << 3.
	pits.clear()
	var clm2 := (director.arena_xl >> 3) - 1
	var row := ((((GmView.yc() >> 8) + 1) << 8) - 24) >> 3
	for _i in (director.arena_w >> 3):
		var clm1 := TileWorld.find_clm_solid(solid, w, h, 0, clm2, row, 1, 0, clm2)
		if clm1 <= clm2:
			break
		clm2 = TileWorld.find_clm_solid(solid, w, h, 1, clm1, row, 1, 0, clm1 + 1)
		pits.append(Vector2i(clm1 << 3, (clm2 - clm1) << 3))
	pit_idx = 0
	# :72-84 Liquid_YT: from viewYB's row at arena_x's column, climb while the
	# liquid tile is 172 (lava); the first other row r gives (r+1)<<3; 16
	# lava rows in a row leave the (viewYB row - 1)<<3 default.
	var lclm := director.arena_x >> 3
	var lrow := GmView.yb() >> 3
	lava_y = (lrow - 1) << 3
	for _i in 16:
		var lv := 0
		if lclm >= 0 and lclm < w and lrow >= 0 and lrow < h and liquid.size() >= w * h:
			lv = liquid[lrow * w + lclm] & 255
		if lv != 172:
			lava_y = (lrow + 1) << 3
			break
		lrow -= 1
	_refresh_tokens()              # Barba_init2:32-33 (0 then refresh)
	if _tex.is_empty():
		_tex["head"] = load("res://assets/enemies/spr_Barba_1a_0.png")
		_tex["head_half"] = load("res://assets/enemies/spr_Barba_1b_0.png")
		_tex["head_full"] = load("res://assets/enemies/spr_Barba_1c_0.png")
		_tex["seg"] = load("res://assets/enemies/spr_Barba_2a_0.png")
	# the art is W/R/B-coded; GM tints it PI_MOB_ORG (Barba_init2.gml:2
	# GO_init_palidx(global.PI_MOB_ORG)) -- the shared mob material recolors
	# only the coding slots, no other colour.
	# Dark rooms (residue R1 item 6): _light_tick picks the lit/dark variant.
	_light_tick(true)


## Barba_init2.gml:1 Boss_init_2, its end: his gates. setup_pits() runs before he is in the room.
func _ready() -> void:
	director.hold_gates(self)


# ---- dark-room mob material (residue R1 item 6) -----------------------------
## GM dims EVERY GOB in dark rooms: GO_add_palidx_set appends the PI_DRK1 set
## to each palette index unless GO_pal_qual_lit (state EXPLODE/DROP or the
## always-bright families Blaze/Item/ElevA/LoDoA/ReFaA/FiRoA/Torch/Fireball/
## Flame — LIGHTING_DARK_ROOMS_PLAN.md §1.3). Bosses are NOT exempt, and
## PalcF_033 is dark class 1 (spawns.json "dark"). Main's re-apply
## sweep only reaches GameObjs (main.gd _apply_room_light), so this Node2D boss
## POLLS GameObj.room_dark_level per tick (the TileWorld brightness-poll
## pattern). Twin copy lives in boss_thunderbird.gd.
var _pal_idx := "ORG"          # Barba_init2.gml:2 GO_init_palidx(PI_MOB_ORG)
var _dark_applied := -999
static var _dark_mob_mats := {}


## Palette.mob_material with the dark variants: level 0 = _MOB00 silhouettes,
## level 1 = the dark set with the W slot taking the LIT mob's R
## (update_scene_palette:6-12 — mirrors game_obj.gd apply_mob_palette).
static func _mob_mat_for(idx: String, lvl: int) -> ShaderMaterial:
	if Palette.room_mob.has(idx):
		return Palette.room_material(idx, lvl)
	if lvl < 0:
		return Palette.mob_material(idx)
	var key := "%s_%d" % [idx, lvl]
	if not _dark_mob_mats.has(key):
		var pal: Array = Palette.dark_mob_colors(lvl, idx)
		if pal.is_empty():
			return Palette.mob_material(idx)
		pal = pal.duplicate()
		if lvl == 1:
			var lit: Array = Palette._config().get("mob_field", {}).get(idx, [])
			if lit.size() > 1:
				pal[0] = lit[1]
		var from_arr := PackedColorArray([Color("#FFFFFF"), Color("#FF0000"),
			Color("#0000FF"), Color("#00FF00"),
			Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
		var to_arr := PackedColorArray()
		for c in pal:
			to_arr.append(Color(str(c)))
		while to_arr.size() < 8:
			to_arr.append(Color(0, 0, 0, 0))
		var mat := ShaderMaterial.new()
		mat.shader = Palette.swap_shader()
		mat.set_shader_parameter("c_from", from_arr)
		mat.set_shader_parameter("c_to", to_arr)
		_dark_mob_mats[key] = mat
	return _dark_mob_mats[key]


## Re-select the material when the room light level changed. The death
## ceremony draws LIT (GM GO_pal_qual_lit exempts state EXPLODE/DROP).
func _light_tick(force := false) -> void:
	var lvl := GameObj.room_dark_level
	if director.death_active():
		lvl = -1
	if not force and lvl == _dark_applied:
		return
	_dark_applied = lvl
	var m := _mob_mat_for(_pal_idx, lvl)
	if m != null:
		material = m


## What the sword, the beam and Link's body can meet: BodyHB row 5, 17 x 25 from the
## head's top left (init_body_hb_data.gml). Nothing while any of the 16 x 16 head is off
## screen (Barba_update.gml:17 `if (!ocs) GOB_update_2()`).
func body_rect() -> Rect2:
	return Rect2(pit_x - 8, y - HH_, 17, 25)


func _on_screen() -> bool:
	return GmView.ocs(pit_x, y, 16, SEG_H) == 0


func beam_rects() -> Array[Rect2]:
	return [body_rect()] if _on_screen() else []


## The head's top edge (y - 8) is above the lava surface (Liquid_YT).
func emerged() -> bool:
	return (y - HH_) < lava_y


func tick(player: Player) -> void:
	if dead:
		return
	_light_tick()   # dark-room mob material (residue R1 item 6)
	# death ceremony (127f strobe -> chain-kill -> EXPLODE to timer 0 -> 32f DROP + xp -> gate opens)
	if director.death_tick(self):
		queue_redraw()
		return
	# shared boss frame: WAITING -> SEAL (camera pin + gates + lock) -> INTRO
	# (255f) -> DUEL. While sealing/intro only presentation runs.
	if not director.frame_gate(self, player):
		_flash_step()                         # :4-8, :17-21 two exits with update_EF11
		queue_redraw()
		return
	# the object pump's `if (timer) timer--` before the step script
	if timer > 0:
		timer -= 1
	_flash_step()                             # Barba_update.gml:12 update_EF11
	if player != null:
		if _touching:                         # :13-16 what the last frame found
			player.take_damage_from(pit_x, false, Balance.value("Barba01", 1, "attack", ATTACK_LEVEL), -1, self)
		if _on_screen() and _gob_update_2(player):
			timer = BossDirector.DEATH_TIMER  # Boss_update_5.gml:5; what follows still runs (:19-)
		# Barba_update.gml:21 facing_dir = dir_to_pc_(id): x < pc.x ? 1 : -1
		facing = 1 if pit_x < player.xl + (Player.WW >> 1) else -1

	match state:
		HIDE:
			# Barba_update.gml:30-55: wait out the timer, then pick a pit —
			# an INNER one (1..w-2) while tokens remain, else an OUTER one
			# (0 or w-1) — and the rise column on its PC-side half.
			if timer == 0 and player != null:
				var pw := pits.size()
				if attack1_tokens:
					pit_idx = 1 + GmEngineRng.irandom(pw - 3)
				else:
					pit_idx = 0 + ((pw - 1) * GmEngineRng.irandom(1))
				bounce_y_dir = GmEngineRng.choose([1, -1])
				var pit := _pit(pit_idx)
				var pc_x := player.xl + (Player.WW >> 1)
				if (pit.x + (pit.y >> 1)) < pc_x:
					pit_x = (pit.x + pit.y) - mini(16, pit.y >> 1)
				else:
					pit_x = pit.x + mini(16, pit.y >> 1)
				state = RISE
		RISE:
			# :56-66 y -= 3 while (tokens && y >= Attack1_Y) ||
			# (!tokens && yt > rm_h - (Segment_COUNT << 4))
			var rm_h := solid_h << 3
			if (attack1_tokens and y >= attack1_y) \
					or (not attack1_tokens and (y - HH_) > rm_h - (SEG_COUNT << 4)):
				y -= 3
			else:
				timer = ATTACK1_DURATION2      # :63
				state = ATTACK
		ATTACK:
			if timer:
				# :74-84 bob: on even timers y += 1 while timer & 32, else -1
				if not (timer & 1):
					y += 1 if (timer & 32) else -1
				if player != null:
					var pr := fire_attack1(player)
					if pr != null and get_parent() != null:
						get_parent().add_child(pr)
					elif pr != null:
						pr.free()                  # parent-less probe tick
			else:
				# :160-170 one Attack1 token per emergence (the :165 refresh
				# is precedence-dead — see the volley header); timer 128
				if attack1_tokens > 0:
					attack1_tokens -= 1
				timer = 128
				state = SINK
		SINK:
			# :239-258 DECEND: y += 2 until yt reaches YT_HIDE; then the
			# ATTACK3 volley at 0 tokens, else HIDE for Attack1_DURATION3
			if (y - HH_) < yt_hide:
				y += 2
			elif attack1_tokens == 0:
				var q2 := 1 if SaveGame.quest_num >= 2 else 0
				a3_tokens = 8 + 3 * q2 \
					+ (((3 * (max_hp - cur_hp)) / max_hp) * 2)   # (HP-hp) div (HP/3)
				a3_tokens += GmEngineRng.irandom(_round_div(a3_tokens, 4))    # round_(t * 0.25)
				a3_timer = 64 + GmEngineRng.irandom(64)
				timer = 0
				state = ATTACK3
			else:
				timer = ATTACK1_DURATION3
				state = HIDE
		ATTACK3:
			# Barba_update.gml:173-238: the boss stays sunken; geysers of
			# Flame2-ver-2 erupt from random pits until the tokens run out.
			if a3_timer > 0:
				a3_timer -= 1
			if a3_timer == 0:
				if a3_tokens > 0:
					a3_tokens -= 1
					# shuffled pit-index pick: [0] when irandom(3) != 0 else
					# [1] (:180-204; the GM _dist1/_dist2 math is dead code);
					# _x = pit xl + (w >> 1)
					var order: Array = []
					for pi in pits.size():
						order.append(pi)
					GmEngineRng.shuffle(order)
					var pick: int = order[0] if not order.is_empty() else 0
					var alt: int = order[1] if order.size() > 1 else pick
					var chosen := _pit(pick if GmEngineRng.irandom(3) else alt)
					var pit_cx := chosen.x + (chosen.y >> 1)
					if player != null and get_parent() != null \
							and get_parent().has_method("spawn_enemy_shot"):
						# dir = sign_(pit < pc.x); xl = pit-4 + 4*(-dir);
						# yt = Liquid_YT (:208-220) — the port's lava_y
						var dir := 1 if pit_cx < player.xl + 8 else -1
						var pr = get_parent().spawn_enemy_shot("flame2v2",
							pit_cx - 4 + 4 * (-dir), lava_y - (17 if from_floor else 0), dir, self)
						if pr != null:
							pr.solid_w = solid_w
							pr.solid_h = solid_h
					if a3_tokens > 0:
						# retimer (:226-229): 16 + 8*(q>=2) + round_(hp/(HP/3))*2
						# + irandom(32); hp/(HP/3) = 3hp/HP exactly
						a3_timer = 16 + (8 if SaveGame.quest_num >= 2 else 0) \
							+ _round_div(3 * cur_hp, max_hp) * 2 \
							+ GmEngineRng.irandom(32)
				if a3_tokens == 0:
					_refresh_tokens()                  # (:233) the ONLY refresh
					state = HIDE
					timer = 96                         # Attack1_DURATION3

	# Killed as he came to the top, RISE gave him the attack's 160 instead of 255 (:63): the
	# strobe opens his mouth, and state_EXPLODE starts at 32, past its flash and sound
	if director.pending:
		director.death_timer = timer
	queue_redraw()


## update_EF11.gml
func _flash_step() -> void:
	if stun_timer > 0:
		stun_timer -= 1
	udp()
	Palette.flash(self, Palette.flash_phase(stun_timer))


## Barba_update.gml:17-20 GOB_update_2: flash count, sword, then whether he touches Link.
## Off screen nothing changes, a touch included. True = killed.
func _gob_update_2(player: Player) -> bool:
	_flash_step()
	var body := body_rect()
	var c := GameObj.sword_contact(player, body, y - HH_, _latch)
	_latch = c[0]
	if c[1]:
		stun_timer = 48                       # damage_gob.gml:7 STUN_DURATION1
		if damage_gob(Player.sword_power(), player, pit_x):
			director.boss_update_5()
			_touching = false
			return true
		GameObj.push_pc_off(player, pit_x)
	_touching = stun_timer == 0 and SpinTrap.can_collide_this_frame(update_idx) \
		and not (GmView.ocs(player.xl + 8, player.yt + (player.hh() >> 1), Player.WW, player.hh()) & 4) \
		and body.intersects(player.body_box())
	return false


## damage_gob.gml:9-16 (the HP leg): hp -= dmg, _StrikeEnemy; a kill plays
## _EnemyDeath and enters state_EXPLODE (timer 37) -- a caller inside the
## Barba update then runs Boss_update_5 (director.boss_update_5()). XP is
## paid at the DROP end: XP_IDX $1D (GameObjectData_Create.gml:1964) -> 700; QUEST 2 += 2
## -> 900. `player`/`go_x` keep the GameObj.damage_gob signature (Barba's
## port hit has no pushback leg). Returns true on the kill.
func damage_gob(dmg: int, _player, _go_x: int) -> bool:
	if director.death_active() and not director.pending:
		return false                                 # state != NORMAL
	cur_hp -= dmg
	GameAudio.play("_StrikeEnemy")
	if cur_hp > 0:
		return false
	director.xp_award = Balance.value("Barba01", 1, "xp", StatTables.xp_for(31 if SaveGame.quest_num > 1 else 29))
	GameAudio.play("_EnemyDeath")                    # damage_gob.gml:14
	director.start_explode_direct()
	return true


## Barba_update.gml:85-153, the Attack1 breath. Window: timer in
## [Attack1_CUE1, CUE1 + DURATION1 - 1] = [64, 79], is_facing_pc, odd
## g.counter1, then _DIST1 = max(0, |x - pc.x| - 16) >> 4 picks the
## dg_PROJ_SPEED column (< 12 columns, or the bounce _C1 from an outer pit),
## a free GOC slot gates the GOC1_create. Barba x = pit_x, y = the head
## centre (head_origin), ww_ 8 (placement sprite 328 16x16).
## `if (!facing_dir) hspd ^= 255` (:107-110 / :144-147) turns the breath to the
## left: facing_dir is +-1 (GOC1_create.gml:45), and `!` of -1 is true in GML
## (only a number above 0.5 counts as true). Returns the unparented shot or null.
func fire_attack1(player: Player) -> Projectile:
	if not (timer >= ATTACK1_CUE1 and timer <= ATTACK1_CUE1 + ATTACK1_DURATION1 - 1):
		return null
	var pc_x := player.xl + (Player.WW >> 1)
	# is_facing_pc.gml: facing_dir == dir_to_pc(id) (xl < pc.xl ? 1 : -1)
	if facing != (1 if pit_x - 8 < player.xl else -1) or not (GameObj.gcounter1 & 1):
		return null
	var dist1 := maxi(0, absi(pit_x - pc_x) - 16) >> 4          # :86-87
	# :88 _C1 = mod_BARBA_PROJ_BOUNCE (1, init_mod_control_props.gml:192) &&
	# (!Pit_idx || Pit_idx == Pit_COUNT - 1)
	var c1 := pit_idx == 0 or pit_idx == pits.size() - 1
	if not (dist1 < PROJ_HSPD.size() or c1) or Projectile.avail_uidx_goc(32) == -1:
		return null
	var col := dist1
	var kind := "fireball2"                                     # projectile_VER 1
	if c1:
		kind = "fireball2v3"                                    # :93-95 ver 3
		col = PROJ_HSPD.size() - 3 - GmEngineRng.irandom(2)                # :103 irandom(2) (GM engine RNG)
	var hs: int = PROJ_HSPD[col]
	var vs: int = PROJ_VSPD[col]
	if facing != 1:
		hs ^= 255                                               # :107-110 / :144-147
	if c1:
		vs ^= 255                                               # :111
	hs = (hs << 2) & 255                                        # :149-150
	vs = (vs << 2) & 255
	var sx := pit_x + (8 + 4) * facing + udp_xoff[0]            # :148-149 x + (ww_+ww_)*dir + dl_xoff[0]
	var sy := int(head_origin().y) + 2                          # :150 y + 2
	var pr := Projectile.make(kind, sx - 4, sy - 8, facing, solid_w << 3)   # set_xy centre -> xl/yt (origin 4,8)
	pr.owner_go = self                 # GOC1_create source_inst = id
	pr.hspd = hs
	pr.vspd = vs
	pr.solid = solid
	pr.solid_w = solid_w
	pr.solid_h = solid_h
	pr.z_index = RenderLayers.HOSTILE_PROJ   # GOC1 shot: Projectile_init -34
	pr.add_to_group("enemies")
	pr.add_to_group("goc")             # dl_goc1 member (despawn_all_goc)
	pr.add_to_group("spawned")
	return pr


## Barba_refresh_Attack1_tokens.gml: BASE 4 + (irandom(VARIENCE 2) - (2 >> 1))
## = 3..5.
func _refresh_tokens() -> void:
	attack1_tokens = 4 + (GmEngineRng.irandom(2) - (2 >> 1))


## dg_PITS row `i` (GM ds_grid_get off the grid reads 0 -> an empty pit).
func _pit(i: int) -> Vector2i:
	if i >= 0 and i < pits.size():
		return pits[i]
	return Vector2i.ZERO


## round_.gml on a non-negative quotient n/d: halves round UP (away from 0),
## everything else to nearest = floor(n/d + 1/2), integer-exact.
static func _round_div(n: int, d: int) -> int:
	return ((n << 1) + d) / (d << 1)


## Barba_udp:17-30 segment wiggle, verbatim: per segment i,
##   _val = ((g.counter1 >> 3) & 7) + i
##   xoff = (_val & 1) * -sign_(_val & 4)   when _val is odd   (= +-1)
##   xoff = (_val & 2) * -sign_(_val & 4)   when _val is even  (= 0 or +-2)
## sign_(0) = -1, so bit-2 CLEAR gives the POSITIVE sign. Probe surface for the b3_ pins.
func seg_xoff(i: int) -> int:
	var v := ((GameObj.gcounter1 >> 3) & 7) + i
	var mag := 1 if (v & 1) else (v & 2)
	return mag * (-1 if (v & 4) else 1)


## Barba_udp:2-15 head pose: sub_state_ATTACK with ((timer-48)&255) < 48 roars,
## alternating 330 (1b, half) on timer bit 4 set / 331 (1c, full) on clear;
## otherwise 329 (1a, closed). Dying, it is the same timer running on.
func head_key() -> String:
	var t := director.gm_timer() if director.death_active() else timer
	if state == ATTACK and ((t - 48) & 255) < 48:
		return "head_half" if (t & 48) >> 4 & 1 else "head_full"
	return "head"


## Barba_udp.gml, with GO_udp_1 and update_draw_xy.
func udp() -> void:
	udp_x = pit_x
	udp_y = y
	udp_xs = facing
	udp_head = head_key()
	for i in SEG_COUNT:
		udp_xoff[i] = seg_xoff(i)


## Composed head-layer origin (world): GM draws the head at (drawX +
## dl_xoff[0], drawY) (Barba_draw.gml:12); the port instance doesn't move, so
## drawX = pit_x and drawY = y, the GM instance centre (head 329 spr_Barba_1a
## 48x16 origin (24,8)). Probe surface for the b3_ pins.
func head_origin() -> Vector2:
	return Vector2(float(pit_x) + seg_xoff(0), float(y))


## GM origin (x, y) for the death shower (state_EXPLODE_step.gml:41-42):
## x = pit_x, y = the head centre.
func gm_xy() -> Vector2i:
	return Vector2i(pit_x, int(head_origin().y))


## Draw one layer the GM way at an explicit WORLD origin point: the sprite's
## own origin (SpriteMeta) lands on the point; flip mirrors about it (Barba is
## a Node2D, so GameObj.draw_gm is re-anchored here on pit/lava space).
func _draw_layer(tex: Texture2D, flip: bool, origin_world: Vector2) -> void:
	if tex == null:
		return
	var nm := tex.resource_path.get_file().trim_suffix(".png")
	nm = nm.substr(0, nm.length() - 2)     # "spr_X_0" -> "spr_X"
	var m := SpriteMeta.info(nm)
	var lp := origin_world - position + Vector2(0, 1)       # GameObjectB_init.gml: DRAW_YOFF
	if flip:
		draw_set_transform(Vector2(lp.x * 2.0, 0.0), 0.0, Vector2(-1, 1))
	var at := lp - Vector2(int(m[2]), int(m[3]))
	if from_floor:
		var seen := Vector2(tex.get_width(), clampf(lava_y - position.y - at.y, 0.0, tex.get_height()))
		draw_texture_rect_region(tex, Rect2(at, seen), Rect2(Vector2.ZERO, seen))
	else:
		draw_texture(tex, at)
	if flip:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	director.draw_hp_bar(self)   # boss-side HP bar (Phase 4/7)
	if director.death_draw(self):   # explosion shower; hide body past the cue
		# state_DROP rising xp at (x, yt) = (pit_x, head centre - hh_ 8)
		director.draw_rising_xp(self, float(pit_x) - position.x, head_origin().y - 8.0 - position.y)
		return
	if udp_y - HH_ >= lava_y:                  # all of him is under the lava
		return
	# Barba_draw.gml:6-12, GM composite verbatim: segments i = 7..1 at
	#   (drawX + dl_xoff[i], drawY + (i<<4)), then the head at
	#   (drawX + dl_xoff[0], drawY). All layers are 48x16 origin (24,8) and
	# drawn with xScale = facing_dir (GO_udp_1; udp never overrides) -> flip =
	# facing < 0. GM's drawX/drawY = the instance centre (pit_x, y).
	# GM draws all 8 rows and lets the lava cover the submerged ones; the port
	# keeps its emergence cull (skip rows whose canvas top is under the lava).
	var flip := udp_xs < 0
	for i in range(SEG_COUNT - 1, 0, -1):
		var oy := udp_y + (i << 4)
		if oy - 8 >= lava_y:      # fully submerged row
			continue
		_draw_layer(_tex.get("seg"), flip, Vector2(udp_x + udp_xoff[i], oy))
	_draw_layer(_tex.get(udp_head), flip, Vector2(udp_x + udp_xoff[0], udp_y))
