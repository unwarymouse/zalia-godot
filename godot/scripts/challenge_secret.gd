class_name ChallengeSecret
extends Node2D
## GM Challenge_Secret01 (WestA_056) — the stand-still-at-the-headstone secret
## (Challenge_Secret01_init_1/2/update/udp/draw). A ghost (spr_NPC_B1/B2 in a
## spell palette) waits hidden 88px LEFT of the headstone. While the PC stands
## PERFECTLY STILL (xScale && !hspd && !vspd && !Input.held; xScale is -1 facing left, so
## only facing right counts) inside an 18x48 box on the headstone, counter1 accrues; at DURATION1 (1800f = 30s) the ghost
## reveals (128f flicker) then drifts RIGHT at 0.25 px/f (hspd 4 in 4.4) through
## 4 waypoints spanning +160px, pausing ~24f each. Reaching the far end it drops
## a P-bag (ItmF0 ver 10), and once that is gone the permanent _Complete flag is set; from then
## on the ghost walks without one. If the PC moves while it walks, it vanishes and is back home.

const DURATION1 := 1800      # standstill frames before the reveal
const DURATION2 := 128       # reveal flicker
const DURATION3 := 64
const HSPD1 := 4             # 4.4 -> 0.25 px/f drift
const RECT_W := 18
const RECT_H := 48

enum St { IDLE, REVEAL, MOVING1, COMPLETE1, DONE }

var scene_key := ""
var spawn_i := -1
var complete := false

var headstone_x := 0
var headstone_y := 0
var ghost_home_x := 0
var ghost_home_y := 0
var gx := 0                  # ghost GM x (sub-pixel accumulator below)
var gy := 0
var _x_sub := 0             # 4.4 fractional accumulator
var move_dir := 1

var st: int = St.IDLE
var timer := 0
var counter1 := 0
var counter2 := -1
var _waypoints: Array[int] = []
var _wp_idx := 0
var item_ref: ItemPickup = null
var _dropped := false
var can_draw_self := true
var hspd := 0                # of this frame: 0 while it waits

# probe hooks (group/tree-free)
var _pc_still_override := -1     # -1 = read live input; 0/1 = force
var _pc_box_override := Rect2()

static var _tex1: Texture2D
static var _tex2: Texture2D


static func make() -> ChallengeSecret:
	var c := ChallengeSecret.new()
	if _tex1 == null:
		_tex1 = load("res://assets/enemies/spr_NPC_B1_0.png")
		_tex2 = load("res://assets/enemies/spr_NPC_B2_0.png")
	c.material = Palette.wrbg_material(Player.SPELL_FLASH_PALS[2].slice(0, 4).map(
		func(h): return Color(h)))                  # init_2:2 PI_SPELL_PC1 + 1
	c.z_index = RenderLayers.CHALLENGE_SECRET   # Challenge_Secret01_init_2.gml:1 -36
	return c


## px,py = the GM spawn top-left (spawn_xl/spawn_yt).
func place_px(px: int, py: int) -> void:
	headstone_x = px + 8
	headstone_y = py + 8
	ghost_home_x = headstone_x - 88
	ghost_home_y = py + 16                 # spawn_yt + hh_ (NPC 16x32)
	gx = ghost_home_x
	gy = ghost_home_y
	_build_waypoints()


## Challenge_Secret01_init_2: 4 cumulative waypoints (~+40 +/- 16 each),
## last forced to home + 160.
func _build_waypoints() -> void:
	_waypoints.clear()
	var x := ghost_home_x
	for _i in 4:
		x += 40 + GmEngineRng.irandom(16) * int(GmEngineRng.choose([1, -1]))
		_waypoints.append(x)
	_waypoints[_waypoints.size() - 1] = ghost_home_x + 160


func _pc_still(player: Player) -> bool:
	if _pc_still_override >= 0:
		return _pc_still_override == 1
	if player == null:
		return false
	return player.x_scale > 0 and player.hspd == 0 and player.vspd == 0 and GameInput.held == 0


## spr_Placement_16x32 round pc.x, pc.y, whatever Link's stance.
func _pc_box(player: Player) -> Rect2:
	if _pc_box_override.size.x > 0:
		return _pc_box_override
	if player != null:
		return Rect2(player.xl, player.yt + (player.hh() >> 1) - 16, 16, 32)
	return Rect2()


func tick(player: Player) -> void:
	hspd = 0
	if timer > 0:
		timer -= 1
	if counter2 >= 0:
		counter2 += 1
	var still := _pc_still(player)

	match st:
		St.IDLE:
			if timer > 0:
				pass
			elif not still:
				counter1 = 0
			else:
				if _headstone_rect().intersects(_pc_box(player)):
					counter1 += 1
				if counter1 >= DURATION1:
					counter1 = 0
					counter2 = 0
					# init_1:17 REVEAL_TRACK "_Cast_Spell_Default"
					GameAudio.play("_Cast_Spell", self)
					timer = DURATION2
					st = St.REVEAL
		St.REVEAL:
			if timer <= 0:
				st = St.MOVING1
		St.MOVING1:
			if not still:
				_wp_idx = 0
				counter1 = 0
				GameAudio.play("_Cast_Spell", self)
				timer = 24
				st = St.COMPLETE1
			elif timer <= 0:
				# drift right at hspd 4 (4.4 -> 0.25 px/f)
				hspd = HSPD1 * move_dir
				_x_sub += hspd
				gx += _x_sub >> 4
				_x_sub &= 15
				if gx >= _waypoints[_wp_idx]:
					_wp_idx += 1
					if _wp_idx >= _waypoints.size():
						_wp_idx = 0
						gx = _waypoints[_waypoints.size() - 1]
						GameAudio.play("_Cast_Spell", self)
						counter2 = 0 if (counter2 & 1) else 1
						timer = DURATION3
						st = St.COMPLETE1
					else:
						timer = 24 + GmEngineRng.irandom(8) * int(GmEngineRng.choose([1, -1]))
		St.COMPLETE1:
			if timer <= 0:
				if gx >= _waypoints[_waypoints.size() - 1]:
					if not complete:
						_drop_reward(player)
					timer = 0
					st = St.DONE
				else:
					# aborted mid-drift: back to the headstone, wait again
					_wp_idx = 0
					gx = ghost_home_x
					gy = ghost_home_y
					st = St.IDLE
		St.DONE:
			if not complete and _dropped and (not is_instance_valid(item_ref) or item_ref.collected):
				complete = true
				if spawn_i >= 0:
					SaveGame.set_challenge(scene_key, spawn_i)
	queue_redraw()


func _headstone_rect() -> Rect2:
	return Rect2(headstone_x - (RECT_W >> 1), headstone_y - (RECT_H >> 1), RECT_W, RECT_H)


func _drop_reward(player: Player) -> void:
	# Challenge_Secret01_update.gml:96 GameObject_create(x - 4, y - 12, 191,
	# 10): obj 191 = ItmF0 (objects.json), ver 10 -> dl_XP[10] = 1000 XP
	var it := ItemPickup.make("ItmF0", 10)
	it.scene_key = scene_key
	GameObj.gm_slot_register(it, "ItmF0")      # GameObject_create.gml:101-116
	it.add_to_group("enemies")
	it.add_to_group("spawned")
	it.place_px(gx - 4, gy - 12)
	if player != null:
		DropFall.attach(it, player)            # Item_update_vertical.gml, as every item
	if is_inside_tree():
		get_parent().add_child(it)
		if player != null:                     # Item_init_2.gml:1-4
			it.settle(player.solid, player.solid_w, player.solid_h)
	item_ref = it
	_dropped = true


## Challenge_Secret01_udp: reveal / move / complete flicker cadence.
func _flicker() -> void:
	can_draw_self = true
	match st:
		St.REVEAL:
			if counter2 < (DURATION2 >> 1):
				can_draw_self = (counter2 & 7) == 0
			elif counter2 < ((DURATION2 >> 1) + (DURATION2 >> 2)):
				can_draw_self = (counter2 & 3) == 0
			else:
				can_draw_self = (counter2 & 1) == 0
		St.MOVING1:
			can_draw_self = (counter2 & 1) == 0
		St.COMPLETE1:
			if counter2 < (DURATION3 >> 2):
				can_draw_self = (counter2 & 1) == 0
			elif counter2 < (DURATION3 >> 1):
				can_draw_self = (counter2 & 3) == 0
			else:
				can_draw_self = (counter2 & 7) == 0
		_:
			can_draw_self = (st != St.IDLE and st != St.DONE)


func _draw() -> void:
	_flicker()
	if not can_draw_self:
		return
	if st == St.IDLE or st == St.DONE:
		return
	# udp:4-11 the second leg frame on 16 of 32 frames while it moves
	var t: Texture2D = _tex2 if hspd != 0 and (GameObj.gcounter1 & 16) == 0 else _tex1
	if t == null:
		return
	# centre on the ghost origin (gx, gy) — no per-sprite offset table
	var sz := t.get_size()
	draw_texture(t, Vector2(gx, gy) - sz * 0.5)
