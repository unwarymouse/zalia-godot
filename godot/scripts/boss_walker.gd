class_name BossWalker
extends GameObj
## What Horsehead, Helmethead and Gooma share (Boss_update_2/3/3a/3b.gml): they stand on
## the floor, never fall, and walk in short legs. Low 7 bits of `counter` = steps left in
## the leg, counted every other frame; bit 7 = away from Link.

var facing := -1
var counter := 0
var dead := false
var shield_idx := 0              # ShieldHB_idx, row of dg_ShieldHB
var director := BossDirector.new()
var _pc: Player = null           # global.pc for the udp scripts


func dir_to_pc(player: Player) -> int:
	return 1 if xl < player.xl else -1


## dg_ShieldHB (init_shield_hb_data.gml): x facing right, x facing left, y, w, h
func shield_rect() -> Rect2:
	var r: Array = CombatData.shield_hb(shield_idx)
	return Rect2(xl + int(r[0] if facing == 1 else r[1]), yt + int(r[2]), int(r[3]), int(r[4]))


## The start of every *_update of these three: dead, or the gates are not shut yet.
## False = nothing else to do this frame.
func boss_begin(player: Player) -> bool:
	_pc = player
	if dead or (boss_death_tick() if is_boss else death_tick()):      # an item guard dies as no boss
		return false
	var t = get("timer")                     # update_GameObjectMgr counts it, always
	if t != null and int(t) > 0:
		set("timer", int(t) - 1)
	clanked = false
	go_cam()
	if not director.frame_gate(self, player) or player == null:
		vitals_tick()
		show_now()
		return false
	return true


func show_now() -> void:
	position = Vector2(xl, yt)
	queue_redraw()


## Boss_update_2.gml. True = killed.
func boss_update_2(player: Player) -> bool:
	vitals_tick()
	gob_1(true)
	go_cs()
	if not (cs & 3):
		step_x_44()
	var r := shield_rect()                   # GOB_shield_collision_1a.gml
	if GmView.rect_in_view(int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)) \
			and enemy_shield_clank(player):
		clanked = true
		return false
	go_cs()
	if gob_2(player):
		return true
	collide_pc(player)
	return false


## GOB_sword_collision_1a.gml with a boss: the blade hurts, throws Link twice as high and
## 24 to the side, and turns the boss toward him.
func boss_blade(player: Player, r: Rect2) -> void:
	if player.iframes_timer > 0 or not r.intersects(player.body_box()):
		return
	player.take_damage_from(xl + (GameObj.gm_dims(self).x >> 1), true, attack_level, -1, self)
	facing = dir_to_pc(player)
	if not player.debug_invincible:
		player.hspd = (24 * facing) & 255


## Boss_update_3a.gml: starts a leg; true = Link is close and the die says attack.
func boss_update_3a(player: Player, near: int, attacking: bool) -> bool:
	var rnd := GmRandom.value(update_idx)
	var d := EnemyFenser.go_dist1(player.xl, xl)     # 8 bits: it wraps in a wide arena
	if d & 128:
		d ^= 255
	if d >= 96 or d >= near:
		if d >= 96 or ((GameObj.gcounter1 & 63) == 0 and (rnd & 3) != 0):
			counter = (counter & 127) | 16
		return false
	if rnd & 7:
		return false
	if (counter & 127) == 0:
		counter = 16 | (rnd & 128)
	return not attacking


## Boss_update_3b.gml: one step of the leg.
func boss_update_3b(dir: int) -> bool:
	if (counter & 127) == 0:
		return false
	hspd = (8 * (-dir if counter & 128 else dir)) & 255
	counter = (counter - (GameObj.gcounter1 & 1)) & 255
	return true


## Boss_update_3.gml, Horsehead and Helmethead. True = Horsehead starts his attack.
func boss_update_3(player: Player, near: int, attacking: bool, turns: bool) -> bool:
	var dir := dir_to_pc(player)
	if (GameObj.gcounter1 & 31) == 0 and turns:
		facing = dir
	hspd = 0
	if (counter & 127) != 0 and facing != dir:
		return false
	boss_update_3b(dir)
	return boss_update_3a(player, near, attacking) and facing == dir


## inRange(counter & 7, 3, 5): the other leg picture
func stride() -> bool:
	return (counter & 7) >= 3 and (counter & 7) <= 5
