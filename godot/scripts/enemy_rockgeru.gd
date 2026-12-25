class_name EnemyRockGeru
extends GameObj
## RockGeru (GObjData "GeruB" -> object "RockGeru": RockGeru_init2/update/udp/draw).
## A wall-hiding whack-a-mole rock-thrower -- NOT a Geru sheet variant. It sits at
## the authored wall top (Wall_Y = spawn_yt), teleports along the view on a
## `counter & 3` cycle (pick X -> rise -> rise more -> sink), and at the top of the
## cycle winds up and hurls ONE PC-aimed rock (Rock3) per pass: horizontal speed =
## (dist-to-PC / 4, toward the PC) + the PC's own hspd, vertical speed from an
## 8-entry lookup keyed by the PC's screen row. Ver 1 (3 spawns, EastA_002) roams
## the view; ver 2 (9 spawns, TownB_000/001/002) keeps to its own wall strip.
## GObjData:2500-2506: RED, hp 1 (dl_HP[$01]=1), xp 50
## (dl_XP[$10]=50), body spr_Geru_3A, body_hb 2.
##
## GM position model: RockGeru NEVER uses gravity/step/cs -- every move is a direct
## set_xy in the FSM. So this tick has no physics tail; yt is script-driven.

# Thrown-rock vertical speed lookup (RockGeru_update.gml:41-43):
#   _data = "DC E4 EC F4 F8 00 00 00"; idx = (pc.yt >> 5) & 7.
# Signed 4.4 bytes: $DC/$E4/$EC/$F4/$F8 = -2.25/-1.75/-1.25/-0.75/-0.5 px/f up;
# $00 = flat. PC high on screen (small idx) -> lobbed higher.
const ROCK_VSPD := [0xDC, 0xE4, 0xEC, 0xF4, 0xF8, 0x00, 0x00, 0x00]


var ver := 1
var ww := 16
var hh := 32
var facing := -1            # facing_dir (dir_to_pc): +1 PC to the right, -1 left
var counter := 0            # FSM axis: advanced ONLY on state transitions (counter & 3)
var timer := 0              # per-frame countdown (GM update_GameObjectMgr: if(timer) timer--)
var behavior := 0           # throw cycle: 0 idle / 1 windup+rock / 2 follow-through
var control := 0            # throw sub-timer ($10 gate between windup and release)
var wall_y := 0             # Wall_Y = spawn_yt (RockGeru_init2.gml:15)
var wall_xl := 0            # ver 2 strip: spawn_xl .. + ("_Clms" hex << 3)
var wall_xr := 0            # (RockGeru_init2.gml:26-54)
static var _clms_rows := {} # Vector2i(x, y) -> wall width px, from spawns.json

# draw overlays (RockGeru_draw: arm behind, rock, then body on top)
var _tex_body: Texture2D    # spr_Geru_3A (16x32, origin 8,16)
var _tex_arm: Texture2D     # spr_Geru_Arm2 (16x16, origin 8,8)
var _tex_rock: Texture2D    # spr_Rock1 (8x16, origin 4,8)
# What RockGeru_udp.gml sets
var udp_flip := false
var udp_arm := false
var udp_rock := false
var udp_arm_x := 0
var udp_arm_y := 0
var udp_arm_sx := -1
var udp_arm_sy := 1
var udp_rock_x := 0
var udp_rock_y := 0


static func make(version: int) -> EnemyRockGeru:
	var r := EnemyRockGeru.new()
	r.ver = version
	r.set_vitals(1, 50)                 # dl_HP[$01]=1 / dl_XP[$10]=50
	r.body_hb_idx = 2                   # HBb (combat.json GeruB body_hb) -- main also set_combat()s
	r.apply_mob_palette("RED")         # RockGeru_init2.gml:11 GO_init_palidx(PI_MOB_RED)
	r.death_body_size = Vector2i(16, 32)
	r._tex_body = load("res://assets/enemies/spr_Geru_3A_0.png")
	r._tex_arm = load("res://assets/enemies/spr_Geru_Arm2_0.png")
	r._tex_rock = load("res://assets/enemies/spr_Rock1_0.png")
	return r


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	wall_y = py                         # Wall_Y = spawn_yt (init2:15)
	var rm := solid_w << 3 if solid_w > 0 else GmView.rm_w
	wall_xl = 0
	wall_xr = rm
	if ver == 2:
		# RockGeru_init2.gml:28-54: the row's "_Clms" extra; none -> the room width
		wall_xl = px
		wall_xr = GameObj.gm_clamp(px + _clms_width(px, py, rm), px, rm)
	position = Vector2(xl, yt)


## The "_Clms" width of the spawn row at (px, py). make() is not handed the row's
## extras, so it is looked up by position: the nine shipped ver-2 rows
## (TownB_000 / 001 / 002) all have different x.
func _clms_width(px: int, py: int, rm: int) -> int:
	if _clms_rows.is_empty():
		var db = JSON.parse_string(ModFiles.text("res://data/spawns.json"))
		for tile in (db as Dictionary).get("tiles", {}).values():
			for s in tile.get("spawns", []):
				if str(s.get("obj", "")) != "GeruB":
					continue
				for e in s.get("extras", []):
					var at := str(e).find("_Clms")
					if at >= 0:
						_clms_rows[Vector2i(int(s.x), int(s.y))] = \
							str(e).substr(at + 5).hex_to_int() << 3
						break
	return _clms_rows.get(Vector2i(px, py), rm)


## RockGeru_update.gml. It never calls GOB_update_2: neither the sword nor a beam can
## reach it behind its wall and it hurts nobody by touch; only its rocks do.
func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		facing = 1 if xl < player.xl else -1     # :9 dir_to_pc
		_throw_cycle(player)                     # :12-59
		vitals_tick()
		_fsm(player)                             # :71-198
	position = Vector2(xl, yt)
	queue_redraw()


## RockGeru_update.gml:12-59 -- the throw cycle. `behavior` runs 1 (windup, rock
## in hand) -> release -> 2 (follow-through) -> idle, gated by `control` ($10
## frames each). Exactly ONE rock is spawned per pass, at the 1->2 transition.
func _throw_cycle(player: Player) -> void:
	if behavior == 0:
		return
	var behavior_copy := behavior
	if control == 0:
		behavior = (behavior + 1) & 0xFF
	if control == 0 and behavior_copy != 2:
		control = 0x10
		if is_inside_tree() and Projectile.pool_free(get_tree()):   # avail_uidx_goc(MAX_GOC1)
			var m := get_parent()
			if m != null and m.has_method("spawn_enemy_shot"):
				var p = m.spawn_enemy_shot("rock3", xl, yt, facing, self)
				if p != null:
					_aim_rock(p, player)
	else:
		if control > 0:
			control -= 1
		else:
			behavior = 0


## Rock launch physics (RockGeru_update.gml:31-43). Horizontal: the byte distance
## to the PC (goDist1), made positive, /4, negated when facing LEFT, + the PC's
## own hspd + a rounding carry. Vertical: the ROCK_VSPD table by (pc.yt >> 5) & 7.
func _aim_rock(p: Projectile, player: Player) -> void:
	# goDist1(): (pc.xl&$FF) + byte(~(xl&$FF)) + (pc.xl in 0..7 carry), &$FF
	var carry_gd := 1 if (player.xl >= 0 and player.xl <= 7) else 0
	var diff := ((player.xl & 0xFF) + (255 - (xl & 0xFF)) + carry_gd) & 0xFF
	if diff & 0x80:                     # negative byte -> magnitude (XOR $FF ~= abs)
		diff ^= 0xFF
	var carry := 1 if (diff & 3) else 0 # low 2 bits -> +1 rounding carry
	diff = diff >> 2                    # distance / 4
	if facing < 0:                      # !facing_dir (facing LEFT) -> aim leftward
		diff ^= 0xFF
	p.hspd = (diff + player.hspd + carry) & 0xFF
	p.vspd = ROCK_VSPD[(player.yt >> 5) & 7]


## RockGeru_update.gml:71-198 -- the `counter & 3` whack-a-mole state machine
## (ver 1). counter advances only on state transitions; timer paces each state.
func _fsm(player: Player) -> void:
	match counter & 3:
		0:
			# Pick a new X within the NES view page, then start rising. The byte
			# math adds pc.hspd THREE times (lead the PC) with carry propagation,
			# then view_xl_og; yt is unchanged (set_xlyt keeps y).
			if timer == 0 and ver == 2:
				_pop_up_v2(player)
				counter = (counter + 1) & 0xFF
			elif timer == 0:
				var rnd := GmRandom.value(update_idx)   # RockGeru_update.gml:1 _RAND = rand()
				var x := rnd >> 1               # 0..127
				var c := rnd & 1
				x += 0x40 + c; c = 1 if x > 0xFF else 0; x &= 0xFF
				x += player.hspd + c; c = 1 if x > 0xFF else 0; x &= 0xFF
				x += player.hspd + c; c = 1 if x > 0xFF else 0; x &= 0xFF
				x += player.hspd + c; c = 1 if x > 0xFF else 0; x &= 0xFF
				x += EnemyAmbush.view_xl_og(player.xl + 8) + c
				xl = x
				timer = (x & 0x1F) + 0x24        # 36..67
				counter = (counter + 1) & 0xFF
		1:
			# Rise 1px/f up to Wall_Y-4, then hold until the timer runs out.
			if timer > 0:
				if yt >= wall_y - 4:
					yt -= 1
			else:
				counter = (counter + 1) & 0xFF
		2:
			# Rise the rest of the way to Wall_Y-$B (11px above the wall top).
			if yt >= wall_y - 0xB:
				yt -= 1
			else:
				timer = (GmRandom.value(update_idx) >> 1) | 0x40   # :116 the frame's _RAND
				counter = (counter + 1) & 0xFF
		3:
			# At the top: while timer>=$11 kick off a throw (once); once timer<$11
			# sink 1px/f back behind the wall; at timer 0 rearm and loop to state 0.
			if timer > 0:
				if timer >= 0x11:
					if behavior == 0:
						behavior = 1
						control = 0x10
				else:
					yt += 1
			else:
				timer |= 0x40                    # 0 -> $40 (the hidden-behind-wall wait)
				counter = (counter + 1) & 0xFF


## RockGeru_update.gml:77-91 (ver 2): a random spot on the part of its wall
## strip that is on camera, led 8 px by the PC's direction. An off-camera strip
## breaks out before both draws and leaves timer 0.
func _pop_up_v2(player: Player) -> void:
	var wx := wall_xl + 8
	var ww_in := wall_xr - wall_xl - 16
	if not (wx < GmView.xl + GmView.w and wx + ww_in > GmView.xl):      # wINw
		return
	var left := maxi(GmView.xl, wall_xl)
	var x := left + GmEngineRng.irandom(mini(GmView.xr(), wall_xr) - left)
	if player.hspd != 0:
		x += 8 if player.hspd < 128 else -8
	xl = GameObj.gm_clamp(x, wall_xl, wall_xr) - 8                      # set_xy: centre
	timer = (GmEngineRng.irandom(255) & 31) + 36


## RockGeru_udp.gml: pose the throwing arm (spr_Geru_Arm2) and, during the windup
## (behavior 1), the held rock (spr_Rock1). Arm is flipped X (armXScale) and, in
## follow-through (behavior 2), inverted Y too; xoff kicks in as `control` winds
## down (<7) and again in follow-through.
func udp() -> void:
	udp_flip = facing < 0
	udp_arm = false
	udp_rock = false
	udp_arm_x = 0
	udp_arm_y = 0
	if behavior != 0:
		udp_arm = true
		var xs := 1 if facing > 0 else -1        # xScale = facing_dir
		udp_arm_sx = xs if behavior != 2 else -xs
		udp_arm_sy = 1 if behavior != 2 else -1
		if control < 7:
			udp_arm_x = -8
		if behavior == 2:
			udp_arm_x = 8
		udp_arm_x *= xs
		if behavior == 2:
			udp_arm_y = 3
		udp_arm_y += -8                          # arm spr is 16x16 (udp comment)
		if behavior == 1:
			udp_rock = true
			udp_rock_x = udp_arm_x + (11 * -udp_arm_sx)
			udp_rock_y = udp_arm_y - 4


func _draw() -> void:
	if not udp_shown():
		return
	var a := _anchor()                  # (ww/2, hh/2) = (8, 16)
	# arm behind, rock, then body on top (RockGeru_draw order)
	if udp_arm and _tex_arm != null:
		_draw_scaled(_tex_arm, a.x + udp_arm_x, a.y + udp_arm_y, 8, 8,
			udp_arm_sx, udp_arm_sy)
	if udp_rock and _tex_rock != null:
		_draw_scaled(_tex_rock, a.x + udp_rock_x, a.y + udp_rock_y, 4, 8,
			-1 if udp_flip else 1, 1)
	if _tex_body != null:
		draw_gm(_tex_body, udp_flip)    # GO_draw_sprite: mirror about anchor when left
	else:
		draw_rect(Rect2(0, 0, ww, hh), Color(1, 0.3, 0.3, 0.8))


## draw_sprite_ with independent x/y scale about the sprite origin (ox,oy) at the
## local point (px,py). Reproduces GM's mirrored/inverted arm draw.
func _draw_scaled(tex: Texture2D, px: float, py: float, ox: int, oy: int,
		sx: int, sy: int) -> void:
	if tex == null:
		return
	draw_set_transform(Vector2(px - sx * ox, py + draw_y - sy * oy), 0.0, Vector2(sx, sy))
	draw_texture(tex, Vector2.ZERO)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
