class_name PushableRefresher
extends GameObj
## GM obj 214 PushableRefresher (PushableRefresher_init2/update/draw, PalcZ_005): a solid pillar
## head with a spinning orb. A stab breaks its push block (`_TargetSpawn<n>`) and puts it back to
## its first place; 32 frames later, once the old one is gone, a fresh one falls in from above
## the view at XL 184. It works again 224 frames after that.

const DUR1 := 32
const DUR2 := 256 - DUR1

enum St { IDLE, TRIGGERED, SPAWNING, COOLDOWN }

var ww := 16
var hh := 16
var st: int = St.IDLE
var timer := 0
var target_i := -1                # the PushA row
var target_row := {}
var scene_key := ""
var world_ref: TileWorld = null
var _old: Pushable = null         # Pushable_inst
var bgr_material: Material = null
var _fx: Node2D = null            # orb, pops and spark: PI_MOB_ORG

static var _tex: Dictionary = {}


static func make(s: Dictionary) -> PushableRefresher:
	var r := PushableRefresher.new()
	r.target_i = int(s.get("target_i", -1))
	if _tex.is_empty():
		var files := {"base": "spr_PillarHead01a", "orb": "spr_Fireball2", "pop1": "spr_pop01_1",
			"pop2": "spr_pop01_2", "pop3": "spr_pop01_3", "spark": "spr_Flame_Small_1a"}
		for k in files:
			_tex[k] = load("res://assets/enemies/%s_0.png" % files[k])
	return r


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(px, py)
	for j in 2:
		for i in 2:
			var cx := (px >> 3) + i
			var cy := (py >> 3) + j
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
				solid[cy * solid_w + cx] = 1


func _ready() -> void:
	if bgr_material != null:
		material = bgr_material
	_fx = Node2D.new()
	_fx.material = Palette.mob_material("ORG", GameObj.dungeon_scene)
	_fx.draw.connect(_draw_fx)
	add_child(_fx)


func tick(player: Player) -> void:
	if timer > 0:
		timer -= 1
	match st:
		St.IDLE:
			if timer == 0:
				_old = null
				if resolve_sword_hit(player, body_box()) == 1:
					_reset_target()
					GameAudio.play("_StrikeEnemy", self)
					timer = DUR1
					st = St.TRIGGERED
		St.TRIGGERED:
			if timer == 0:
				st = St.SPAWNING
		St.SPAWNING:
			if timer == 0 and not is_instance_valid(_old):
				_spawn_fresh_block(player)
				timer = DUR2
				st = St.COOLDOWN
		St.COOLDOWN:
			if timer == 0:
				st = St.IDLE
				_sword_latch = false
	queue_redraw()
	if _fx != null:
		_fx.queue_redraw()


func _reset_target() -> void:
	if target_i < 0:
		return
	if is_inside_tree():
		for p in get_tree().get_nodes_in_group("pushables"):
			if p is Pushable and (p as Pushable).spawn_i == target_i \
					and (p as Pushable).scene_key == scene_key and GameObj._inst_live(p):
				_old = p
				_old.destroy()
				break
	SaveGame.reset_pushable(scene_key, target_i)


func _spawn_fresh_block(player: Player) -> void:
	if target_i < 0 or get_parent() == null:
		return
	SaveGame.save_pushable(scene_key, target_i, 184, GmView.yt - 48)
	Pushable.spawn(get_parent(), self if player == null else player, target_row, scene_key, target_i)


func _draw() -> void:
	draw_gm(_tex.get("base"), false)


## PushableRefresher_draw, 4 px under the middle.
func _draw_fx() -> void:
	match st:
		St.IDLE:                              # sprite 364, a quarter turn every 2 frames
			_fx.draw_set_transform(Vector2(8, 12), -(((GameObj.gcounter0 >> 1) & 3) ^ 3) * PI / 2.0)
			_fx.draw_texture(_tex.orb, Vector2(-4, -8))
		St.TRIGGERED:
			var t := timer - (DUR1 - 12)
			if t > 0:
				_mirrored(_tex.pop3 if t <= 4 else _tex.pop2 if t <= 8 else _tex.pop1, t - 1 < 2)
		St.COOLDOWN:
			if timer < 8:
				_mirrored(_tex.spark, not (timer & 1))
			elif timer < 16 and timer & 1:
				_mirrored(_tex.spark, not (timer & 2))


func _mirrored(tex: Texture2D, flip: bool) -> void:
	_fx.draw_set_transform(Vector2(8, 12), 0.0, Vector2(-1 if flip else 1, 1))
	_fx.draw_texture(tex, Vector2(-4, -4))
