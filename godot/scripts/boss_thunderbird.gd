class_name BossThunderbird
extends Node2D
## Thunderbird (Great Palace guardian), Thunderbird_update.gml whole: after
## the 144f intro it drifts toward the PC (hspd 16 * dir_to_pc re-aimed on
## every 32nd g.counter1, :72-76) with a 4-frame vspd bob between +-16
## (:57-71), raining Fireball2 v2 (:41-54). Nothing touches it until THUNDER
## wounds it (`hp < HP`, :18-33): then the BodyHB (row 12, the face) takes
## the sword / beam. Face + blue palette once
## wounded (Thunderbird_udp).

const W := 48
const H := 80

var pos := Vector2.ZERO         # mirror of (xl, yt) for the draw/probe surface
var hspd := 0                   # signed-byte 4.4 speeds (updateX/updateY)
var vspd := 8                   # Thunderbird_init2.gml:12 vspd = 8
var hspd_sub := 0
var vspd_sub := 0
var dead := false
var counter := 0                # Thunderbird_init2.gml:13 — the bob phase counter
var revealed := false
var facing := -1        # GM facing_dir = dir_to_pc (Thunderbird_update.gml:74)
# Thunderbird_udp.gml with GO_udp_1; `position` is the place he is drawn at (update_draw_xy)
var udp_seen := false   # can_draw_self: off at every step (g_Step_A2.gml:7), on in udp
var udp_xs := -1        # xScale
var udp_face := ""      # Face_sprite, none until he is wounded
var udp_wings := 12     # Wings_yoff

var arena_w := 512
const ATTACK_LEVEL := 6       # Thunderbird01 atk 6 (combat.json / GameObjectData_Create data_go_prop2)
var max_hp := Balance.value("Thunderbird01", 1, "hp", StatTables.hp_for(27))   # GameObjectData_Create.gml:1973 HP_IDX $1B -> 192
var cur_hp := max_hp
# react_proj 0xFF00 (combat.json Thunderbird01 = 65280): the >>8 CLANK byte,
# low byte 0 -> the PC sword beam disintegrates off it (GOB_body_collide_pc_proj)
# but never damages it. PlayerBeam reads this + beam_rects.
var react_proj := 0xFF00
var _latch := false              # cs & 32, one wound per swing
var stun_timer := 0
var solid_w := 0
var solid_h := 0
var solid: PackedInt32Array = PackedInt32Array()
# director fields (BossDirector reads xl/yt/solid/solid_w/solid_h/position)
var xl := 0
var yt := 0
var is_boss := true
var director := BossDirector.new()

static var _tex := {}


## BodyHB row 12 = (10, 3, 13, 24) off (xl, yt) (combat.json Thunderbird01
## body_hb 12 = GameObjectData_Create dg_BODY_HB).
const BODY_HB := Rect2i(10, 3, 13, 24)


func place_px(px: int, py: int) -> void:
	pos = Vector2(px, py)
	position = pos
	xl = px
	yt = py
	if director.arena_x < 0:
		director.arena_x = px + 16      # fallback; main sets s.arena_x (_Arena_x180)
	director.gates_enabled = false      # GM object 34: excluded from ArenaGate
	director.start_timer = 144          # Boss_update_start Thunderbird intro (:22)


# ---- dark-room mob material (residue R1 item 6) -----------------------------
## GM dims EVERY GOB in dark rooms (GO_add_palidx_set PI_DRK1 — bosses are not
## in the always-bright families; LIGHTING_DARK_ROOMS_PLAN.md §1.3) and
## PalcG_021 is dark class 1 (spawns.json "dark"). Main's re-apply
## sweep only reaches GameObjs, so this Node2D boss polls
## GameObj.room_dark_level per tick. Twin copy lives in boss_barba.gd.
var _pal_idx := "RED"          # Thunderbird_init2.gml:8; "BLU" once wounded
var _dark_applied := -999
static var _dark_mob_mats := {}


## Palette.mob_material with the dark variants (level-1 W slot <- the LIT
## mob's R, update_scene_palette:6-12 — mirrors game_obj.gd apply_mob_palette).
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


var _anchored := false


func _ready() -> void:
	if _tex.is_empty():
		_tex["body"] = load("res://assets/enemies/spr_Thunderbird_Body_1a_0.png")
		_tex["face_a"] = load("res://assets/enemies/spr_Thunderbird_Face_1a_0.png")
		_tex["face_b"] = load("res://assets/enemies/spr_Thunderbird_Face_1b_0.png")
		_tex["wings"] = load("res://assets/enemies/spr_Thunderbird_Wings_1a_0.png")
		_tex["wings2"] = load("res://assets/enemies/spr_Thunderbird_Wings_1b_0.png")
	# W/R/B-coded art: GM tints PI_MOB_RED at init (Thunderbird_init2.gml:8),
	# then PI_MOB_BLU permanently once wounded (Thunderbird_udp.gml:13-15) --
	# see the reveal swap in apply_thunder().
	# Dark rooms (residue R1 item 6): _light_tick picks the lit/dark variant.
	_light_tick(true)
	var mn := get_parent()
	if _anchored or mn == null or solid.is_empty() or director.arena_x < 0:
		return
	var pc = mn.get("player") if "player" in mn else null
	if pc != null:
		# Boss_init_2.gml:10 viewYC() at create -- GmView, snapped by main
		# before populate (g_Room_Start.gml:758-782 precede :812)
		anchor_spawn(pc.xl + 8, GmView.yc())


## Thunderbird_init2.gml:8-9 anchor:
##   var _DIST = viewW_() + ww_ + ($02<<3);   // 240 + 16 + 16 = 272
##   Boss_init_2b(_DIST);                     // fully OFF-VIEW, away from the PC
## Placement sprite 333 spr_Thunderbird_Placement 32x80 -> ww_ = 16. Y stays
## the RAW data spawn (PalcG_021 y=96) -- the old -40 hand offset is deleted.
## He must FLY IN: the port sweep starts moving toward the arena.
func anchor_spawn(pc_x: int, view_yc: int = -1) -> void:
	_anchored = true
	# GameObject_create.gml:47-48 (before the init2 re-anchor): facing_dir =
	# dir_to_pc_1() from the AUTHORED spawn x, hspd = (8 * facing_dir) & 255
	facing = 1 if int(pos.x) + 16 < (8 if GameObj.pc_unplaced else pc_x) else -1
	hspd = (8 * facing) & 255
	director.prepare_arena(self, view_yc)
	var xc := director.init_2b_xc(int(pos.x) + 16, pc_x, 272)
	pos.x = float(xc - 16)
	xl = int(pos.x)
	position = pos.floor()


func tick(player: Player) -> void:
	if dead:
		return
	_light_tick()   # dark-room mob material (residue R1 item 6)
	xl = int(pos.x)
	yt = int(pos.y)
	udp_seen = false
	# death ceremony (pending strobe / EXPLODE shower / DROP rise; BossDirector)
	if director.death_tick(self):
		queue_redraw()
		return
	# shared boss frame: SEAL (camera pin) -> INTRO (144f) -> DUEL. No gate
	# (object 34). Before the lock only update_EF11 runs, in the intro nothing (:4-16).
	if not director.frame_gate(self, player):
		if director.st == BossDirector.St.WAITING:
			_ef11()
		queue_redraw()
		return

	if player != null and revealed:
		# :18-33 `hp < HP`: only a wounded Thunderbird collides. borderInRect(8,
		# BodyHB, view) gate; sword/beam only while the PC is not stabbing
		# down/up.
		var hb := body_rect()
		if _border_in_view(hb):
			var stabbing := player.behavior == Player.Behavior.STAB_DOWN \
				or player.behavior == Player.Behavior.STAB_UP
			if not stabbing:
				var hit := GameObj.sword_contact(player, hb, yt, _latch)
				_latch = hit[0]
				if hit[1]:
					stun_timer = 48                 # damage_gob.gml:7 STUN_DURATION1
					if damage_gob(Player.sword_power(), player, xl + 16):   # real attack table
						# Boss_update_5 at :34 -> pending; the rest of the step still runs
						director.boss_update_5()
					else:
						GameObj.push_pc_off(player, xl + 16)
			# Touching him does NOT hurt: GOB_body_collide_pc_body_1a (:29-32)
			# only sets his cs bit 16, and nothing on his path reads it (no
			# enemy_collide_pc_body / PC_take_damage). Only his Fireball2 hurts.

	_ef11()                                                  # :39 update_EF11
	if player != null:
		# Thunderbird_update.gml:41-54: _TIMING = 31 >> (hp < hp_CUE1), hp_CUE1
		# = min(96, HP) (Thunderbird_init2.gml:15); !(g.counter1 & _TIMING) &&
		# a free GOC slot -> GOC1_create(xl + 12, yt, facing_dir, projectile 237
		# Fireball2 ver 2 (Thunderbird_init2.gml:4-7)); hspd = 2 << (RandomOG[2]
		# & 3), negated when RandomOG[2] & 4; vspd = 240 (-1 px/f, then the
		# ver-2 vspd_adj 1 gravity of init_Fireball2.gml:7-9).
		var timing := 31 >> (1 if cur_hp < mini(96, max_hp) else 0)
		if (GameObj.gcounter1 & timing) == 0 and get_parent() != null \
				and Projectile.avail_uidx_goc(32) != -1:
			var pr := Projectile.make("fireball2v2", xl + 12, yt, facing, arena_w)
			var rb := GmRandom.byte(2)               # ds_list_find_value(g.dl_RandomOG, 2)
			pr.hspd = (2 << (rb & 3)) & 255
			if (rb & 4) != 0:
				pr.hspd = (-pr.hspd) & 255
			pr.vspd = 240
			pr.solid = solid
			pr.solid_w = solid_w
			pr.solid_h = solid_h
			# Thunderbird_update.gml:52 GO_depth_init(other.depth - 1) = -27: just in
			# front of the boss (-26; equal z, added after it), behind PC shots (-32)
			pr.z_index = RenderLayers.GOB
			pr.add_to_group("enemies")
			pr.add_to_group("goc")                   # dl_goc1 member (despawn_all_goc)
			pr.add_to_group("spawned")
			get_parent().add_child(pr)

	# :55-56 updateX / updateY (4.4 signed bytes, sub-pixel carry)
	var sx := FixedMath.step_44(hspd, hspd_sub)
	xl += sx[0]
	hspd_sub = sx[1]
	var sy := FixedMath.step_44(vspd, vspd_sub)
	yt += sy[0]
	vspd_sub = sy[1]
	# :57-71 the bob: on every 4th g.counter1, |vspd| == 16 flips the phase
	if not (GameObj.gcounter1 & 3):
		if FixedMath.abs8b(vspd) == 16:
			counter = (counter + 1) & 255
		if counter & 1:
			vspd = (vspd + 1) & 255
		else:
			vspd = (vspd - 1) & 255
	# :72-76 re-aim on every 32nd frame: facing_dir = dir_to_pc (xl-based)
	if not (GameObj.gcounter1 & 31) and player != null:
		facing = 1 if xl < player.xl else -1
		hspd = (16 * facing) & 255
	pos = Vector2(xl, yt)
	queue_redraw()


## update_EF11.gml. What moves after it is drawn one step behind its hitbox.
func _ef11() -> void:
	if stun_timer > 0:
		stun_timer -= 1
	if director.pending:                     # the step that killed him: Boss_update_5.gml:6 came first
		director.dying -= 1
		stun_timer = director.dying
	udp()
	Palette.flash(self, Palette.flash_phase(stun_timer))      # :15-18


## Thunderbird_udp.gml, with GO_udp_1 and update_draw_xy.
func udp() -> void:
	udp_seen = true
	udp_xs = facing
	udp_face = face_key() if revealed else ""
	udp_wings = wings_yoff()
	position = Vector2(xl, yt)


## Beam-hittable region for PlayerBeam's react_proj scan = the body box (the
## same rect the sword tests). The beam clanks/disintegrates off it (react_proj
## 0xFF00); it deals no HP damage (only THUNDER + the sword face-hit wound it).
func beam_rects() -> Array[Rect2]:
	if not revealed or not _border_in_view(body_rect()):
		return []                            # :18-21 GOB_body_collide_pc_proj gate
	return [body_rect()]


## GM x, y for the death's explosions (state_EXPLODE_step.gml:41-46): the middle of his
## 32x80 placement sprite 333, origin 16, 40 (GameObjectData_Create.gml:859).
func gm_xy() -> Vector2i:
	return Vector2i(xl + 16, yt + 40)


func body_rect() -> Rect2:
	return Rect2(xl + BODY_HB.position.x, yt + BODY_HB.position.y,
		BODY_HB.size.x, BODY_HB.size.y)


## borderInRect.gml(8, BodyHB, view): t = clamp(8, 1, min(all sides)); true
## when any border strip's 1-D extent lies inside the view's (wINwAll /
## hINhAll, mixed axes verbatim).
func _border_in_view(r: Rect2) -> bool:
	var ax := int(r.position.x)
	var ay := int(r.position.y)
	var aw := int(r.size.x)
	var ah := int(r.size.y)
	var t := clampi(8, 1, mini(mini(aw, ah), mini(GmView.w, GmView.h)))
	return _in_all(ax, t, GmView.xl, GmView.w) or _in_all(ay, t, GmView.yt, GmView.h) \
		or _in_all(ax + aw - t, t, GmView.xl, GmView.w) \
		or _in_all(ay + ah - t, t, GmView.yt, GmView.h)


static func _in_all(a: int, t: int, b: int, bw: int) -> bool:
	return a >= b and a + t <= b + bw


## THUNDER (update_spell_effects.gml:9-58): the ONLY way to first wound
## Thunderbird — it reveals the face and opens the sword gate
## (Thunderbird_update.gml:18 `hp < HP`).
func apply_thunder() -> void:
	# :29-31 skip unless state NORMAL and react_thunder. Thunderbird_init2.gml
	# :16 zeroes react_thunder; Thunderbird_update.gml:7-14 sets it to
	# REACT_THUNDER (Thunderbird01 _ReactThun 3) only once start_timer has run
	# out = the director's DUEL phase.
	if dead or director.st != BossDirector.St.DUEL \
			or (director.death_active() and not director.pending):
		return
	# :47-49 react_thunder 3: _DAMAGE = 2 (no ocs gate) -> :53-56
	# damage_gob(id, 2, 0)
	reveal()
	stun_timer = 48                      # damage_gob.gml:7 STUN_DURATION1
	var mn := get_parent()
	var pc = mn.get("player") if mn != null else null
	# damage_gob(id, 2, 0) from update_spell_effects -- OUTSIDE the update, so
	# a kill is state_EXPLODE timer 37 with no Boss_update_5 / strobe
	if damage_gob(2, pc, xl + 16):
		return
	if pc != null and pc.behavior != Player.Behavior.STAB_DOWN:
		# :18-27 argument2 0 -> pushback_pc_and_go(id): the PC is shoved 4 away
		# from x = xl + ww_ (placement 32 wide) with g.control1_timer =
		# Pushback_DURATION 24 (pushback_pc_and_go.gml:12-16). The GO half
		# (hspd_pushback 12, :17-27) has no target: this file's sweep motion
		# is not GM's updateX, so it is not applied.
		pc.pushback(int(pos.x) + 16, 4)
		pc.control1_timer = 24


## hp < HP from here on: his face is open, and the palette stays PI_MOB_BLU
## (Thunderbird_udp.gml:13-15), the dim variant of it in a dark room.
func reveal() -> void:
	revealed = true
	_pal_idx = "BLU"
	_light_tick(true)


## damage_gob.gml:9-16 + :33 (the HP leg): hp -= dmg, _StrikeEnemy; a kill
## plays _EnemyDeath and enters state_EXPLODE timer 37 (director); a caller
## inside Thunderbird_update then runs Boss_update_5. The XP, XP_IDX $20
## (GameObjectData_Create.gml:1973) -> 1000, is paid at the DROP end. Death spawns nothing: GM
## creates ShadowLonk01 (obj 35) ONLY from its PalcG_064 room row
## (rm_data_init_Palc_G.gml:1408, main's ShadowLonk01 dispatch). Returns true
## on the kill. `player`/`go_x` keep the GameObj.damage_gob signature.
func damage_gob(dmg: int, _player, _go_x: int) -> bool:
	if director.death_active() and not director.pending:
		return false                     # state != NORMAL
	cur_hp -= dmg
	GameAudio.play("_StrikeEnemy")
	if cur_hp > 0:
		return false
	director.xp_award = Balance.value("Thunderbird01", 1, "xp", StatTables.xp_for(32))
	GameAudio.play("_EnemyDeath")
	director.start_explode_direct()
	return true


## Thunderbird_udp:18-19 Wings_yoff = ((g.counter1 & 6) >> 1) + 12 -- 12..15
## on a period-8 flap. Probe surface.
func wings_yoff() -> int:
	return ((GameObj.gcounter1 & 6) >> 1) + 12


## Thunderbird_udp:3-11: once wounded, 335 (Face_1a) while !(g.counter1 & 24),
## else 336 (Face_1b) -- an 8-on/24-off blink. Probe surface.
func face_key() -> String:
	return "face_a" if (GameObj.gcounter1 & 24) == 0 else "face_b"


## Draw one 48x80 centre-origined layer the GM way: origin lands at the
## placement anchor (16, 40) + off, mirroring about it when facing left
## (xScale = facing_dir; the udp never overrides it). Placement = sprite 333
## spr_Thunderbird_Placement 32x80 origin (16,40), so every layer's canvas
## sits at local (-8, off.y) -- 8 px WIDER than the box on each side.
func _draw_layer(tex: Texture2D, off: Vector2) -> void:
	if tex == null:
		return
	var nm := tex.resource_path.get_file().trim_suffix(".png")
	nm = nm.substr(0, nm.length() - 2)     # "spr_X_0" -> "spr_X"
	var m := SpriteMeta.info(nm)
	var a := Vector2(16, 40 + 1) + off                      # GameObjectB_init.gml: DRAW_YOFF
	if udp_xs < 0:
		draw_set_transform(Vector2(a.x * 2.0, 0.0), 0.0, Vector2(-1, 1))
	draw_texture(tex, a - Vector2(int(m[2]), int(m[3])))
	if udp_xs < 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	director.draw_hp_bar(self)   # boss-side HP bar (Phase 4/7)
	if director.death_draw(self):   # shower past the cue / DROP: body hidden
		# rising xp at (x, yt) = (xl + ww_ 16, yt) local
		director.draw_rising_xp(self, 16.0, 0.0)
		return
	if not udp_seen:
		return
	# Thunderbird_draw.gml:6-9, GM order + offsets verbatim:
	#   draw_sprite_(337, 0, drawX, drawY + Wings_yoff, -1, xScale)   wings 1a
	#   draw_sprite_(338, 0, drawX, drawY + (Wings_yoff << 1), -1, xScale)
	#   GO_draw_sprite(334)            -- body at (drawX, drawY)
	#   GO_draw_sprite(Face_sprite)    -- 0 until wounded (draw_sprite_ skips 0)
	# -- the WINGS are the BOTTOM layers (behind the body), 1b at DOUBLE the
	# 12..15 flap offset; the face tops the stack.
	_draw_layer(_tex.get("wings"), Vector2(0, udp_wings))
	_draw_layer(_tex.get("wings2"), Vector2(0, udp_wings << 1))
	_draw_layer(_tex.get("body"), Vector2.ZERO)
	# Face_sprite stays 0 until hp < HP (udp:3-11; draw_sprite_ skips 0)
	if udp_face != "":
		_draw_layer(_tex.get(udp_face), Vector2.ZERO)
