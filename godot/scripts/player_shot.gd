class_name PlayerShot
extends Node2D
## Link's shots (PCProj; dl_goc2): the sword beam and the FIRE spell's flame. Both fly
## straight at 2 px a frame, through walls, and are gone as soon as their centre leaves the
## view (update_pc_proj_1b.gml, ocsH4). main starts them (_spawn_pc_proj) and steps them
## after the object pump (update_pc_proj, g_Step_A2.gml:49).

const HSPD := 32                 # spawn_pc_proj.gml:104, 4.4: 2 px a frame
const DISINTEGRATE := 242        # disintegrate_counter of a shot that hit something
const BODY := Rect2(2, 4, 4 + 1, 6 + 1)   # PCProj_init.gml:14-17, HB_ADJ_W / _H = 1

var facing := 1
var hspd := HSPD                 # signed 4.4 units
var _spent := false              # state_EXPLODE: harmless from here on
var _disint := 0                 # disintegrate_counter: +2 a frame, gone when it wraps

static var _dis1: Texture2D
static var _dis2: Texture2D


## PCProj_init_vars.gml:11-13: 1 = beam, 2 = fire.
func type_bits() -> int:
	return 0


func in_state_normal() -> bool:
	return not _spent


## GM xl / yt of the 8x16 sprite.
func origin() -> Vector2:
	return position


func body_rect() -> Rect2:
	return Rect2(origin() + BODY.position, BODY.size)


func _launch(dir: int) -> void:
	facing = dir
	hspd = HSPD * dir
	if _dis1 == null:
		_dis1 = load("res://assets/enemies/spr_Projectile_Disintegrate1_0.png")
		_dis2 = load("res://assets/enemies/spr_Projectile_Disintegrate2_0.png")


## GOB_body_collide_pc_proj.gml:31-37 / GOB_shield_collision_1a.gml: it stops dead and
## falls apart.
func _spend() -> void:
	_spent = true
	hspd = 0
	_disint = DISINTEGRATE


## One update_pc_proj. The enemies test the shots inside their own steps, so first comes
## what it hits where the last frame left it, then its move.
func tick(player) -> void:
	if not _spent and is_inside_tree():
		_damage_enemies(get_tree().get_nodes_in_group("enemies"), player as Player)
		if not _spent:
			_hit_node_bosses()
	if not _step_life():
		queue_redraw()
		return
	position.x += hspd / 16.0
	var o := origin()
	if not GmView.ocs_h4(GmView.ocs(int(o.x) + 4, int(o.y) + 8, 8, 16)):
		queue_free()
		return
	if _spent:
		_disint = (_disint + 2) & 255
		if _disint == 0:
			queue_free()
	queue_redraw()


## update_pc_proj.gml:13-33. False = the shot does not move on this frame.
func _step_life() -> bool:
	return true


## GOB_shield_collision_1a and GOB_body_collide_pc_proj for every enemy. A low react_proj
## bit takes the hit and lets the shot fly on, a high one stops it; neither = no contact.
func _damage_enemies(enemies: Array, player: Player = null) -> void:
	var me := body_rect()
	var bit := type_bits()
	for e in enemies:
		if not is_instance_valid(e) or not (e is GameObj) or e is NPC:
			continue
		if e is EnemyBubble and (e as EnemyBubble).is_dormant:
			continue                             # react_proj 0 until it wakes
		var go := e as GameObj
		if go.dstate != GameObj.DState.NORMAL:
			continue
		if go.has_method("shield_rect"):
			var sh: Rect2 = go.shield_rect()
			if sh.size.x > 0 and sh.intersects(me):
				_spend()
				GameAudio.play("_HitShield")
				return
		if not go.proj_open or go.react_proj == 0 or go.stun_timer > 0:
			continue                             # :1-12
		var body: Rect2 = go.body_box()
		if not body.intersects(me):
			if go._shot_latch and not _other_shot_in(body):
				go._shot_latch = false           # :15-18 cs &= ~64
			continue
		var push := false
		if go.react_proj & bit:
			var held: bool = go._shot_latch or go._sword_latch      # cs & 96
			push = (not held) or pc_pushback_behavior(player)       # :24
			if not held:
				go._shot_latch = true
				go.shot_hit = true
				var cx := int(body.position.x + body.size.x * 0.5)
				# :28 damage_gob(id, dl_ATTACK_DAMAGE[level_atk], 1): no PC push
				if go.damage_from_sword(Player.sword_power(), null, cx):
					go.die_start()
					# EXPLODE never consumes hspd_pushback (GOB_update_1 runs only from
					# the NORMAL updates), so the :40 write is unobservable
					continue
		var clank := ((go.react_proj >> 8) & bit) != 0
		if push or clank:
			# :38-41 set_go_hspd_pushbback(id, 12 * facing_dir): 24 while stunned
			go.set_pushback((12 * facing) & 255)
		if clank:
			_spend()                             # silent: only a shield sounds
			return


## collide_pc_proj.gml looks at every shot: the latch holds while any of them is inside.
func _other_shot_in(body: Rect2) -> bool:
	if not is_inside_tree():
		return false
	for grp in ["beams", "player_flames"]:
		for sh in get_tree().get_nodes_in_group(grp):
			if sh != self and is_instance_valid(sh) and sh.in_state_normal() \
					and body.intersects(sh.body_rect()):
				return true
	return false


## Barba and Thunderbird are no GameObj, so the scan above skips them.
func _hit_node_bosses() -> void:
	var me := body_rect()
	for b in get_tree().get_nodes_in_group("boss"):
		if not is_instance_valid(b) or b is GameObj or not b.has_method("beam_rects") \
				or not ((int(b.get("react_proj")) >> 8) & type_bits()):
			continue
		for r in b.beam_rects():
			if (r as Rect2).intersects(me):
				_spend()
				return


## GOB_body_collide_pc_proj.gml:24 — the PC behaviors that let a latched enemy
## (cs & 96 already set) still be pushed: STAB_UP, STAB_DOWN, DAMAGE and the
## HOLD_ITEM1-4 poses (port HOLD1 / HOLD3).
static func pc_pushback_behavior(pc: Player) -> bool:
	if pc == null:
		return false
	return pc.behavior in [Player.Behavior.STAB_UP, Player.Behavior.STAB_DOWN,
		Player.Behavior.DAMAGE, Player.Behavior.HOLD1, Player.Behavior.HOLD3]


## The shot's own sprite, and whether it is upside down.
func _sprite() -> Texture2D:
	return null


func _flip_v() -> bool:
	return false


## usd_pc_proj_1a.gml:21-55 / usd_pc_proj_1b.gml: orange, and always lit once it falls
## apart or burns. A beam changes every other frame, to blue in a lit room and to Link's own
## colours in a dark one, where both are dimmed.
func _colors() -> Array:
	var lvl := GameObj.room_dark_level
	var beam := type_bits() == 1 and not _spent
	var alt := beam and (GameObj.gcounter1 & 2) != 0
	if beam and lvl >= 0:
		if alt:
			return Array(Player.palette_colors(3, false)).slice(0, 4)
		return _hex(Palette.room_mob_colors("ORG", lvl))
	return _hex(Palette.mob_colors("BLU" if alt else "ORG", GameObj.dungeon_scene))


static func _hex(row: Array) -> Array:
	var out := []
	for v in row.slice(0, 4):
		out.append(Color(str(v)))
	return out


func _draw() -> void:
	var pal := _colors()
	material = Palette.wrbg_material(pal) if pal.size() == 4 else null
	var at := origin() - position + Vector2(4, 8)
	var tex := _sprite()
	if _spent:
		tex = _dis2 if (_disint & 8) else _dis1      # usd_pc_proj_1b
	if tex == null:
		return
	if not _spent:
		draw_set_transform(at, 0.0, Vector2(facing, -1 if _flip_v() else 1))
		at = Vector2.ZERO
	draw_texture(tex, at - Vector2(tex.get_width() >> 1, tex.get_height() >> 1))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
