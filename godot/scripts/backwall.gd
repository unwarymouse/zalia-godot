class_name Backwall
extends Node2D
## GM obj 44 Backwall01 — the PalcZ_011 rising lava wall (Backwall_init2/update/draw, ver 1,
## extras `_Depth-145 _Min_Y68 _Direction08 _Speed08 _Delay80`): after a 128-frame delay it
## rises to 0.5 px/f, between its spawn row and Y_MIN 0x68. Once Link's feet are 8 px under
## its edge he loses all his life, is locked, and sinks a pixel a frame until his head is
## under: then he is dead.

const SPEED1 := 8                 # `_Speed08`, 4.4: 0.5 px/f

var spawn_y := 0
var wall_y := 0                   # GM y: 8 under the spawn row until it starts (hh_ of the 16x16)
var y_min := 0
var delay := 64
var pc_is_drowning := false
var _mag := 0                     # |vspd| in 4.4 units
var _sub := 0                     # vspd_sub, sixteenths
var _moving := false

static var _ts: Texture2D


## `mat` = the room's PI_BGR3.
static func make(s: Dictionary, mat: Material = null) -> Backwall:
	var w := Backwall.new()
	w.material = mat
	if _ts == null:
		_ts = load("res://assets/tilesets/ts_Natural_1a_WRB.png")
	# extras: _Delay<hex> (default 64), _Min_Y<hex> (raw px)
	for e in s.get("extras", []):
		var es := str(e)
		var p := es.find("_Delay")
		if p >= 0:
			w.delay = _hex(es.substr(p + 6))
		p = es.find("_Min_Y")
		if p >= 0:
			w.y_min = _hex(es.substr(p + 6))
	w.z_index = 62                # GM _Depth-145: an FG slot, over sprites
	return w


func place_px(_px: int, py: int) -> void:
	spawn_y = py
	wall_y = py + 8


func tick(player: Player) -> void:
	if delay > 0:
		delay -= 1
	if _moving:
		# update.gml:26-46, :58-75: 2 a frame towards the cap, and 1 more after the step
		_mag = mini(_mag + 2, SPEED1)
		_sub -= _mag
		wall_y += _sub >> 4
		_sub &= 15
		wall_y = GameObj.gm_clamp(wall_y, y_min, spawn_y)
		_mag += 1
	elif delay == 0:
		_moving = true
	if player != null and not player.is_dead:
		var hh := player.hh()
		if pc_is_drowning:
			player.yt += 1
			player.position = Vector2(player.xl, player.yt)
			if player.yt > wall_y:                       # pc.y > y + pc.hh_
				player._start_death()
		elif player.yt + hh - 8 > wall_y:
			pc_is_drowning = true
			Player.hp = 0                                # -get_stat_max("_Heart")
			player.pc_lock = true
			player.behavior = Player.Behavior.DAMAGE
			player.stun_timer = 16
			GameAudio.play("_PC_Damage", player)
	queue_redraw()


## Backwall_draw.gml: two rows of wave tiles drifting right a pixel every 8 frames, and the
## palette's "R" down to 8 px under the view.
func _draw() -> void:
	var x := GmView.xl - 8 + ((GameObj.gcounter0 >> 3) & 7)
	var n := (GmView.w >> 3) + 1
	for i in n:
		draw_texture_rect_region(_ts, Rect2(x + (i << 3), wall_y, 8, 8), Rect2(0, 120, 8, 8))
		draw_texture_rect_region(_ts, Rect2(x + (i << 3), wall_y + 8, 8, 8), Rect2(64, 120, 8, 8))
	var h := GmView.yb() + 8 - (wall_y + 16)
	if h > 0:
		draw_rect(Rect2(x, wall_y + 16, n << 3, h), Color.RED)


static func _hex(s: String) -> int:
	var v := 0
	var neg := false
	var i := 0
	if s.begins_with("-"):
		neg = true
		i = 1
	while i < s.length():
		var d := "0123456789ABCDEF".find(s.substr(i, 1).to_upper())
		if d < 0:
			break
		v = (v << 4) | d
		i += 1
	return -v if neg else v
