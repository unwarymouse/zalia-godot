class_name Pushable
extends GameObj
## GM obj 213 PushA (Pushable_init2/update, destroy_Pushable): a statue block Link shoves with
## the bracelet. It is a solid object (GameObj.solid_insts).
##   push:  22 frames held against it, bracelet, both on the floor, the far side clear; then a
##          16 px slide at 0.5 px/f that takes Link along when he touches or stands on it
##   fall:  nothing under it and on the 8 px grid. It crushes enemies; landing on Link or on
##          another solid object breaks it, and it is back at its first place on the next visit
##   place: kept per spawn in SaveGame.pushables (f.dm_quests <dk>_XL/_YT/_Rm). Ver 1 keeps the
##          place it was made at, ver 2 and 3 where they stand. Ver 3 falls on into the room
##          below through an open bottom exit.

const PUSH_DUR := 22
const MOVE_DIST := 16
const HSPD1 := 8              # 0.5 px/f
const VSPD_GRAV := 4
const VSPD_MAX := 112         # 7 px/f
## build_pal(16569540, 6579300, C_BLK1, C_BLK1, -2, -2, -2, -2): the row of the room's
## palette it stands in is repainted.
const ROW_COLORS := ["#C4D4FC", "#646464", "#010101", "#010101",
	"#C4D4FC", "#646464", "#010101", "#010101"]

var ver := 1
var ww := 16
var hh := 48
var dead := false
var moving_dir := 0          # 0 still, 1 right, 2 left, 4 falling
var push_counter := 0
var home_xl := 0
var scene_key := ""
var spawn_i := -1
var y_despawn := 1 << 30
var _body_yoff := 0
var _tex: Texture2D


static func make(v: int) -> Pushable:
	var p := Pushable.new()
	p.ver = v
	p.z_index = RenderLayers.GOB2
	# g.Pushable_SPR2 = 597 (spr_Statue_4d), g.Pushable_SPR1 = 595 (spr_Statue_4b)
	p._tex = load("res://assets/enemies/%s_0.png" % ("spr_Statue_4d" if v == 3 else "spr_Statue_4b"))
	p._body_yoff = 0 if v == 3 else 3
	p.set_cs_row(23)
	p.vspd_grav = VSPD_GRAV
	p.ogr = 2
	p.death_body_size = Vector2i(16, 48)
	p.set_own("PushA", v)
	p.attack_level = int(CombatData.obj("PushA", v).get("atk_lvl", 2))
	return p


## GameObject_create + Pushable_init2 of spawn row `row` (row `idx` of room `scene`) under
## `parent`; `grids` is anything that holds the room's grids.
static func spawn(parent: Node, grids: GameObj, row: Dictionary, scene: String, idx: int) -> Pushable:
	var p := make(int(row.get("ver", 3)))
	p.solid = grids.solid
	p.solid_w = grids.solid_w
	p.solid_h = grids.solid_h
	p.scene_key = scene
	p.spawn_i = idx
	p.spawn_idx = idx
	p.persist_room = scene
	for g in ["enemies", "pushables", "spawned"]:
		p.add_to_group(g)
	p.set_combat("PushA", p.ver)
	p.set_cs_row(23)                         # CS_OFF_IDX by its height
	p._mob_idx = ""                          # a room palette row, not the table's PI_MOB_ORG
	p.material = null
	p.place_px(int(row.get("x", 0)), int(row.get("y", 0)))
	GameObj.gm_slot_register(p, "PushA")
	if parent.has_method("dress_push_block"):
		parent.dress_push_block(p, row)
	parent.add_child(p)
	return p


## Pushable_init2: on the 8 px grid, or where it was left.
func place_px(px: int, py: int) -> void:
	xl = (px >> 3) << 3
	yt = py
	var saved = SaveGame.get_pushable(scene_key, spawn_i)
	if saved != null:
		xl = (int(saved.x) >> 3) << 3
		yt = int(saved.y)
	SaveGame.save_pushable(scene_key, spawn_i, xl, yt)
	home_xl = xl
	position = Vector2(xl, yt)
	y_despawn = GmView.cam_yb_max() + 24
	if ver == 2 and yt >= y_despawn:
		dead = true                          # it fell out of the room for good
		visible = false
		return
	add_to_solid_insts(1)                    # its box comes with the first update


func _box() -> void:                             # update_body_hb_3a
	solid_box = Rect2i(xl, yt + _body_yoff, ww, hh)


## Pushable_update
func tick(player: Player) -> void:
	if dead:
		_gone()
		return
	if death_tick():
		if _death_done:
			_gone()
		return
	if ver != 1:
		SaveGame.save_pushable(scene_key, spawn_i, (xl >> 3) << 3, yt)
	if ver == 2 and yt >= y_despawn:
		_gone()
		return
	vitals_tick()                            # update_EF11: it is drawn where the step began
	queue_redraw()
	go_cs()
	_box()
	if moving_dir != 0:
		push_counter = 0
	hspd = 0
	if ver == 3 and _falls_through():
		return
	if not (cs & 4) and (xl & 7) == 0 and moving_dir != 4:
		moving_dir = 4
	if moving_dir == 4:
		_fall(player)
	else:
		if moving_dir != 0 and (xl & 7) == 0 \
				and (cs & moving_dir or not _clear_at(xl + (ww + 1 if moving_dir == 1 else -1))):
			moving_dir = 0
			home_xl = xl
		elif moving_dir != 0:
			_slide(player)
		else:
			_try_push(player)


## Ver 3 out of the room or out of sight, over an open bottom exit: it drops into the room there.
func _falls_through() -> bool:
	var r := Rect2i(xl, yt, ww, hh)
	if r.intersects(Rect2i(0, 0, solid_w << 3, solid_h << 3)) and r.intersects(GmView.rect()):
		return false
	var m := get_parent()
	if m == null or not m.has_method("block_exit_room"):
		return false
	var room: String = m.block_exit_room(r)
	if room == "":
		return false
	SaveGame.save_pushable(scene_key, spawn_i, (xl >> 3) << 3, -hh, room)
	print("Pushable %s:%d moved to %s" % [scene_key, spawn_i, room])
	queue_free()
	return true


func _fall(player: Player) -> void:
	vspd = (mini(abs8b(vspd), VSPD_MAX) * byte_dir(vspd)) & 255
	go_update_y(VSPD_GRAV)
	go_cs()
	if cs & 4:
		if btm_inst != null:
			destroy()
		else:
			solid_clip_correction(0)
		moving_dir = 0
		vspd = 0
		home_xl = xl
		GameAudio.play("_BlockBreak")
		return
	_box()
	_crush_enemies()
	if player == null or yt + hh >= player.yt + player.cs_lft[1].y:
		return
	var a := Vector2i(player.xl, player.yt) + (player.cs_lft[0] as Vector2i)
	var b := Vector2i(player.xl + player.cs_rgt[0].x, player.yt + player.cs_lft[1].y)
	if solid_box.grow(-2).intersects(Rect2i(a, b - a)):
		destroy()
		GameAudio.play("_BlockBreak")
		player.take_damage_from(xl + (ww >> 1), false, attack_level, -1, self)


func _slide(player: Player) -> void:
	hspd = (HSPD1 * bit_dir(moving_dir)) & 255
	var x_prev := xl
	step_x_44()
	GameAudio.fire_request()                             # aud_play_fire(1)
	GameAudio.keepalive("_ElevatorMove", self)
	if xl != x_prev and player != null:
		var near := player.cs_rgt if moving_dir == 2 else player.cs_lft
		if _touches(player, near[0]) or _touches(player, near[1]) \
				or (player.cs & 4 and not (player.cs & moving_dir)
					and (_touches(player, player.cs_btm[0]) or _touches(player, player.cs_btm[1]))):
			player.xl += xl - x_prev
			player.position.x += xl - x_prev
	if absi(xl - home_xl) >= MOVE_DIST:
		moving_dir = 0
		home_xl = xl


## One of Link's points on the block's box.
func _touches(player: Player, o: Vector2i) -> bool:
	return solid_box.has_point(Vector2i(player.xl + o.x, player.yt + o.y))


func _clear_at(x: int) -> bool:
	for i in hh >> 3:
		var y := yt + (i << 3) + 4
		if collide_solid_grid(x, y) != 0 or collide_solid_inst(x, y) != null:
			return false
	return true


func _try_push(player: Player) -> void:
	var qual := -1
	var dir := GameInput.held & (GameInput.L | GameInput.R)
	if cs & 4 and Player.items & 128 and player != null and player.ogr == 0 \
			and not (GameInput.held & GameInput.D) and dir != 0:
		if dir & GameInput.R:
			if player.xl + 8 <= xl + (ww >> 1) and _pressed(player, player.cs_rgt) \
					and _clear_at(xl + ww + 1):
				qual = 1
		elif player.xl + 8 >= xl + (ww >> 1) and _pressed(player, player.cs_lft) \
				and _clear_at(xl - 1):
			qual = 1
	push_counter = maxi(0, push_counter + qual)
	if push_counter >= PUSH_DUR:
		push_counter = 0
		moving_dir = 1 if dir & GameInput.R else 2


## Link's side against the block: one of its points on it, and neither on a wall tile instead.
func _pressed(player: Player, side: Array) -> bool:
	var a := _touches(player, side[0])
	var b := _touches(player, side[1])
	return (a or b) and (a or not _wall(player, side[0])) and (b or not _wall(player, side[1]))


func _wall(player: Player, o: Vector2i) -> bool:
	return collide_solid_grid(player.xl + o.x, player.yt + o.y) & 1 != 0


## `with (Enemy)`: only Enemy descendants, no townsfolk, statues, items or blocks.
func _crush_enemies() -> void:
	if not is_inside_tree():
		return
	for e in get_tree().get_nodes_in_group("enemies"):
		if e == self or not (e is GameObj) or not (e as GameObj).is_gob1():
			continue
		var g := e as GameObj
		if g.dstate != DState.NORMAL or g.stun_timer > 0 or g.cur_hp <= 0:
			continue
		var d := GameObj.gm_dims(g)
		if maxi(g.yt + d.y - 8, g.yt + (d.y >> 1)) >= yt + hh \
				and g.body_box().intersects(Rect2(solid_box)):
			crush_kill(g)


## damage_gob(id, hp, 0): a kill by the ordinary way; XP is paid once, at the DROP end. A boss
## outside its own update gets the direct 37 frame EXPLODE.
func crush_kill(g: GameObj) -> void:
	if g.damage_gob(g.cur_hp, null, g.xl + (GameObj.gm_dims(g).x >> 1)):
		if g.is_boss:
			g.boss_explode_direct()
		else:
			g.die_start()


## destroy_Pushable(id, 1)
func destroy() -> void:
	SaveGame.reset_pushable(scene_key, spawn_i)
	moving_dir = 0
	vspd = 0
	GameAudio.play("_EnemyDeath")
	dstate = DState.EXPLODE
	death_timer = EXPLO_DUR
	if _death_fx == null:
		_death_fx = DeathFX.new()
		add_child(_death_fx)


## Its _Spawn_Permission stays 0: not here again during this visit to the area.
func _gone() -> void:
	var m := get_parent()
	if m != null and m.has_method("record_kill"):
		m.record_kill(spawn_i, 0, scene_key)
	queue_free()


func _draw() -> void:
	if _tex != null and (dstate == DState.NORMAL or death_body_visible()):
		draw_gm(_tex, false)
