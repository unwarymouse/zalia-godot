class_name EnemyBalshot
extends GameObj
## Balshot (Balshot_init1/init2/update/udp.gml): an eye in the wall that shoots straight
## ahead every Shoot_cooldown + 1 frames. It is solid, wears the room's palette and hurts
## nobody by touch; a standing or crouching stab destroys it and opens the wall.

var facing := -1
var ww := 8
var hh := 8
var shoot_cooldown := 95
var shoot_timer := 1
var proj_hspd := 32
var proj_atk := 3
var proj_kind := "bullet1"
var _placed := false
var _tex: Texture2D            # eye closed (spr_Balshot01a)
var _tex_open: Texture2D       # eye open (spr_Balshot01b)
var bgr_material: Material = null


## `s` = the spawn row (extras carry _Direction / _Cooldown / _Speed).
static func make(s: Dictionary) -> EnemyBalshot:
	var b := EnemyBalshot.new()
	b.facing = -1 if int(s.get("dir", -1)) < 0 else 1
	b.z_index = RenderLayers.GOB   # Balshot_init1.gml:1 GameObjectB_init -> Enemy -26 (:11)
	for e in s.get("extras", []):
		if typeof(e) != TYPE_STRING:
			continue
		if (e as String).begins_with("_Cooldown"):
			b.shoot_cooldown = ("0x" + (e as String).substr(9)).hex_to_int()
		elif (e as String).begins_with("_Speed"):
			b.proj_hspd = ("0x" + (e as String).substr(6)).hex_to_int()
		elif (e as String).begins_with("_Delay"):
			b.shoot_timer += ("0x" + (e as String).substr(6)).hex_to_int()
		elif (e as String).begins_with("_Projectile_Object"):
			b.proj_kind = (e as String).substr(18).to_lower()
		elif (e as String).begins_with("_Projectile_Attack_Level"):
			b.proj_atk = ("0x" + (e as String).substr(24)).hex_to_int()
	b.set_combat("Balshot01", 1)
	b.set_vitals(StatTables.hp_for(1), 20)      # HP_IDX 1, dl_XP[12]
	# Balshot_udp: the shipped art is the Balshot01a/b eye pair (the old
	# spr_SpikeBall09 was a wrong-variant pick -- Geldarm-class)
	b._tex = load("res://assets/enemies/spr_Balshot01a_0.png")
	b._tex_open = load("res://assets/enemies/spr_Balshot01b_0.png")
	if b._tex != null:
		b.ww = b._tex.get_width()
		b.hh = b._tex.get_height()
	return b


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func tick(player: Player) -> void:
	if not _placed:                          # Balshot_init2.gml:63-69
		_placed = true
		if bgr_material != null:
			material = bgr_material
		_write_footprint()
	if not go_begin():
		return
	if shoot_timer > 0:
		shoot_timer -= 1
	else:
		shoot_timer = shoot_cooldown
	if shoot_timer == 0 and Projectile.avail_uidx_goc(32) != -1:
		_fire()
	if player != null and GmView.ocs_hv2(go_ocs()) and resolve_sword_hit(player, body_box()) == 2:
		_clear_footprint()
	vitals_tick()
	queue_redraw()


## GOC1_create(x + 9 * dir, y - 4): the shot's left edge and top
func _fire() -> void:
	var host := get_parent()
	if host == null or not host.has_method("spawn_enemy_shot"):
		return
	var shot = host.spawn_enemy_shot(proj_kind, xl + (ww >> 1) + ((ww >> 1) + 5) * facing,
		yt + (hh >> 1) - 4, facing, self)
	if shot != null:
		shot.hspd = (proj_hspd * facing) & 255
		shot.attack_level = proj_atk


func _clear_footprint() -> void:
	if solid.is_empty():
		return
	for i in maxi(1, ww >> 3):
		for j in maxi(1, hh >> 3):
			var cx := (xl >> 3) + i
			var cy := (yt >> 3) + j
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
				solid[cy * solid_w + cx] = 0


func _write_footprint() -> void:
	if solid.is_empty():
		return
	for i in maxi(1, ww >> 3):
		for j in maxi(1, hh >> 3):
			var cx := (xl >> 3) + i
			var cy := (yt >> 3) + j
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
				solid[cy * solid_w + cx] = 1


var udp_open := false


## Balshot_udp.gml: a blink while stunned, else open for the shot (two frames before it, and
## for the first quarter of the wait after it).
func udp() -> void:
	if stun_timer > 0:
		udp_open = (stun_timer & 4) != 0
	else:
		udp_open = shoot_timer < 2 or shoot_timer >= (shoot_cooldown >> 2) * 3


func _draw() -> void:
	if not udp_shown():
		return
	if _tex == null:
		draw_circle(Vector2(ww >> 1, hh >> 1), ww >> 1, Color(0.5, 0.5, 0.55))
		return
	# GO_udp_1.gml xScale = facing_dir, which never changes
	draw_gm(_tex_open if udp_open and _tex_open != null else _tex, facing < 0)
