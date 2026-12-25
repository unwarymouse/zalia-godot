class_name EnemyFloat
extends GameObj
## Non-gravity enemies, ported from their GML updates:
##  BUBBLE (Bubble_update): constant-velocity bouncer, reflects off solids.
##  MOA (Moa_update): floating eye — drifts toward the player horizontally,
##    vertical wander within a band (view-top relative; here map-relative).
##  GIRU (Girubokku_update): slow hover-crawler — bobs vertically on counter
##    bits, walks toward the player at 0.5 px/f, random pauses.
##  MOBY (Moby_update): spawner bird — dives at 2 px/f until it reaches Link's
##    height, then levels off into a 2 px/f horizontal strafe.
##  MAU (Mau_update): zig-zag stair flier — alternates vertical/horizontal legs
##    on counter bits, shoots a bullet every 64 frames while facing Link;
##    ver 2 teleports to Link's front when he turns his back (dist >= 24).

enum Kind { BUBBLE, MOA, GIRU, MOBY, MAU }

var kind: int = Kind.BUBBLE
var ver := 1
var counter := 0
var timer := 0
var facing := -1
var dead := false
var sword_immune := false
var shield_idx := 0             # GM ShieldHB_IDX (GiruA only: Girubokku_init2.gml:5)
var _faced_once := false        # GameObject_create dir_to_pc_1, on the first tick

# Moa_init2.gml:14-17 / Moa_update.gml state. _hspd_dir 0 = not created yet.
var _hspd_dir := 0
var _impel_dir := 0             # hspd_impel_dir
var _far := true                # ver 3: depth == DEPTH1 (275)
# What the udp scripts set
var udp_tex: Texture2D
var udp_flip := false
var udp_hspd := 0               # Moa: its parts follow the speed
var udp_up := false             # Moa: yScale -1

var _tex_a: Texture2D
var _tex_b: Texture2D


## Build + configure a float from a typed EnemyDef (the reusable step-5
## builder; shared by make/make_generic and, later, the composed path). The
## float family is uniformly 16px.
static func _apply_def(f: EnemyFloat, d: EnemyDef) -> void:
	f.kind = d.kind
	f.set_cs_row(4)
	f.oneway_uses_vsub = true
	if d.hp > 0:
		f.set_vitals(d.hp, d.xp)
	if d.palette != "":
		f.apply_mob_palette(d.palette)
	if d.sprite_a != "":
		f._tex_a = load("res://assets/enemies/%s_0.png" % d.sprite_a)
	f._tex_b = f._tex_a if d.sprite_b == "" \
		else load("res://assets/enemies/%s_0.png" % d.sprite_b)
	f.sword_immune = d.sword_immune
	f.counter = d.counter_init
	if d.bounce_speed > 0:
		# BubbA (legacy float path; main builds BubbA as EnemyBubble):
		# Bubble_init2.gml:43-73 -- no draw: _DIR_DATA defaults to 10 without
		# a spawn "_Direction", bit_dir(10 & 3) = -1, bit_dir(10 & 12) = -1
		f.hspd = (d.bounce_speed * -1) & 255
		f.vspd = (d.bounce_speed * -1) & 255


## Data-driven roster floater (enemies.json entry) — giru-style hover-chaser.
static func make_generic(e: Dictionary) -> EnemyFloat:
	var d := EnemyDef.new()
	d.kind = Kind.GIRU
	d.hp = int(e.hp)
	d.xp = int(e.xp)
	d.palette = str(e.pal)
	d.sprite_a = str(e.spr_a)
	d.sprite_b = str(e.spr_b)
	var f := EnemyFloat.new()
	_apply_def(f, d)
	return f


## Concrete, version-resolved def for a placed float. This is the static
## config that used to live inline in make(); now a typed, .tres-bakeable
## Resource assembled in one place.
static func _def_for(name: String, version: int) -> EnemyDef:
	var d := EnemyDef.new()
	d.id = name
	match name:
		"BubbA":
			d.kind = Kind.BUBBLE
			d.palette = "RED"
			d.sprite_a = "spr_Skull_1a_WRB"
			d.sprite_b = "spr_Skull_2a_WRB"
			d.sword_immune = true          # classic Bubbles shrug off the sword
			d.bounce_speed = 16
		"Moa_A":
			# GObjData Moa rows: v1 RED 8/10, v2 BLU 48/50, v3 BLU 1/0
			d.kind = Kind.MOA
			d.hp = 1 if version == 3 else (48 if version == 2 else 8)
			d.xp = 0 if version == 3 else (50 if version == 2 else 10)
			d.palette = ["RED", "PUR", "BLU"][clampi(version, 1, 3) - 1]   # Moa_init2.gml:1-9, :32
			d.sprite_a = "spr_Moa1"
			d.sprite_b = "spr_Moa2"
		"GiruA":
			# GObjData Girubokku row: hp16 xp20; Girubokku_init2:8 palidx RED
			d.kind = Kind.GIRU
			d.hp = 16
			d.xp = 20
			d.palette = "RED"
			d.sprite_a = "spr_Girubokku1"
			d.sprite_b = "spr_Girubokku2"
		"MobyA":
			d.kind = Kind.MOBY
			d.hp = 3                       # hp_idx 3 / xp_idx 2
			d.xp = 2
			d.palette = "ORG"
			d.sprite_a = "spr_Moby1"
			d.sprite_b = "spr_Moby2"
		"Mau_A":
			d.kind = Kind.MAU
			d.hp = 2                       # hp_idx 2 / xp_idx 5|7
			d.xp = 7 if version == 2 else 5
			d.palette = "RED"
			d.sprite_a = "spr_Mau1"        # single sprite (b reuses a)
			d.counter_init = 255           # Mau_init2: first shot lands frame one
	return d


static func make(obj_name: String, version: int) -> EnemyFloat:
	var f := EnemyFloat.new()
	f.ver = version
	_apply_def(f, _def_for(obj_name, version))
	if obj_name == "GiruA":
		f.shield_idx = 6
	return f


## GM per-area override (W3 polish-B): Moa_init2.gml:32-42 -- ver 2 in TownA
## re-applies GO_init_palidx(PI_MOB_PUR), sets XP_IDX $0E -> 30 xp
## (init_data_xp.gml) and DROP_BITS $00. init2 runs AFTER the data grid, so
## this set_combat override mirrors the order (both spawn paths call
## set_combat last -- main.gd:2207/:2902).
func set_combat(nm: String, version: int) -> void:
	super(nm, version)
	if kind == Kind.MOA and ver == 3:             # Moa_init2.gml:21-26; green stays as painted
		Palette.change_room_mob("BLU", ["#FCFCFC", "#FCFCFC", "#3CBCFC", "#00FF00"])
	if kind == Kind.MOA and ver == 2 and GameObj.area_prefix == "TownA":
		apply_mob_palette("PUR", dungeon_scene)   # GO_init_palidx(PI_MOB_PUR)
		xp_award = 30                             # XP_IDX $0E -> 30
		drop_class = 0                            # DROP_BITS $00


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		match kind:
			Kind.BUBBLE:
				_tick_bubble(player)
			Kind.MOA:
				_tick_moa(player)
			Kind.GIRU:
				_tick_giru(player)
			Kind.MOBY:
				_tick_moby(player)
			Kind.MAU:
				_tick_mau(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _dir_to_pc(player: Player) -> int:       # dir_to_pc.gml
	return 1 if xl < player.xl else -1


## Rows with no script of their own (main builds BubbA as EnemyBubble).
func _tick_bubble(player: Player) -> void:
	step_x_44()
	step_y_44()
	update_cs_base(1 if not (hspd & 128) else -1)
	if cs & 3:  # wall: reflect horizontal
		hspd = (256 - hspd) & 255
	if cs & 4 and not (vspd & 128):  # floor: bounce up
		vspd = (256 - vspd) & 255
	elif cs & 8 and vspd & 128:  # ceiling: bounce down
		vspd = (256 - vspd) & 255
	vitals_tick()
	combat_tail(player, not sword_immune)


## Moa_update.gml.
func _tick_moa(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)                      # its update_EF11 runs, CROSS or not
		return
	gob_2a(player)
	# :7-10: a ver 2 (NEED_CROSS) Moa counts and draws only while Link has the CROSS
	if ver != 2 or (Player.items & 32):
		vitals_tick()
	collide_pc(player)
	if ver == 3:
		_tick_moa_v3()
		return
	if _hspd_dir == 0:
		# GameObject_create: hspd = (8 * dir_to_pc_1()) & 255; Moa_init2.gml:14-17
		hspd = (8 * first_dir(player)) & 255
		_hspd_dir = byte_dir(hspd)
		_impel_dir = _hspd_dir
	# :18-25 the X step is the inertia speed + the PC's speed + a 0.5 px pull
	# toward the PC; hspd itself is restored
	var keep := hspd
	var dir := _dir_to_pc(player)
	var carry := 1 if xl < player.xl or (player.xl < 0 and xl >= 0) else 0   # DC91_carry
	var h: int = hspd + player.hspd + carry
	h = h + ((8 * dir) & 255) + (1 if h > 255 else 0)
	hspd = h & 255
	step_x_44()
	hspd = keep
	facing = _hspd_dir
	if counter == 0:                                    # :26-53
		if timer == 0:
			counter = 1
			_impel_dir = facing
			var dist := yt - _view_yt_og(player)
			if dist >= 200:
				vspd = 248
			elif dist < 72:
				vspd = 8
			else:
				vspd = 248 if (GmRandom.value(update_idx) & 1) else 8
	else:                                               # :54-64
		go_update_y(0)
		hspd = (hspd - _impel_dir) & 255
		if hspd == ((32 * -_impel_dir) & 255):
			counter = 0
			timer = 32
		_hspd_dir = byte_dir(hspd)


## Moa ver 3 (:66-98, MazIs_166): sweeps the room at 20/16 px and turns 5/8 of
## a half-room from its centre, passing behind the scenery one way and in front of
## it the other (:85-92).
func _tick_moa_v3() -> void:
	var half := GmView.rm_w >> 1
	var cx := xl + 8
	if _hspd_dir == 0:                                  # Moa_init2.gml:27-40
		_hspd_dir = -1 if cx > half else 1
		hspd = (20 * _hspd_dir) & 255
		_impel_dir = _hspd_dir
		counter = 0
	if counter == 0:
		if (1 if cx > half else -1) == byte_dir(hspd) and absi(cx - half) >= (half >> 3) * 5:
			counter = 1
			_impel_dir = -byte_dir(hspd)
	else:
		go_update_y(0)
		if GameObj.gcounter0 & 1:
			hspd = (hspd + _impel_dir) & 255
		if hspd == ((20 * _impel_dir) & 255):
			counter = 0
			_swap_depth()
		_hspd_dir = byte_dir(hspd)
	step_x_44()
	facing = _hspd_dir


## Moa_update.gml:84-92: ver 3 goes behind the scenery (275) and in front of it
## (-275) by turns.
func _swap_depth() -> void:
	var mn := get_parent()
	if mn == null or not mn.has_method("gm_depth_z"):
		return
	_far = not _far
	z_index = mn.gm_depth_z(275 if _far else -275)


## Moa_udp.gml, Girubokku_udp.gml:2-9, Moby_udp.gml (GOB_udp_1(8), dl_sprites = [1, 2]);
## Mau has one sprite.
func udp() -> void:
	udp_flip = facing < 0                               # GO_udp_1.gml
	if kind == Kind.MOA:
		udp_hspd = hspd
		udp_up = (GameObj.gcounter1 & 16) == 0
		if ver == 3:                                    # Moa_udp.gml:44-47
			can_draw = (GameObj.gcounter0 & 1) != 0
	elif kind == Kind.GIRU:
		udp_tex = _tex_a if gm_timer(timer) & 127 else _tex_b
	else:
		udp_tex = _tex_b if GameObj.gcounter1 & 8 else _tex_a


## g.view_yt_og = clamp(pc.y - 120, cam_yb_min() - 240, cam_yb_max() - 240)
## (update_view_og.gml:6).
func _view_yt_og(player: Player) -> int:
	return GameObj.gm_clamp(player.cy() - 120, GmView.cam_yb_min() - 240,
		GmView.cam_yb_max() - 240)


## ShieldHB in world space. GOB_shield_collision_1a runs on eye-closed frames
## only (Girubokku_update.gml:5, :27).
func shield_rect() -> Rect2:
	if shield_idx <= 0 or timer > 0:
		return Rect2()
	var r: Array = CombatData.shield_hb(shield_idx)
	return Rect2(xl + (int(r[0]) if facing > 0 else int(r[1])), yt + int(r[2]),
		int(r[3]), int(r[4]))


## Girubokku_update.gml: it goes on while stunned.
func _tick_giru(player: Player) -> void:
	if not _faced_once:
		_faced_once = true
		facing = first_dir(player)
	collide_pc(player)                                  # last frame's touch
	if timer > 0:                                       # eye open: only hits
		gob_2(player)
		return
	if counter & 32:
		vspd = 248 if counter & 64 else 8
		go_update_y(0)
	counter = (counter + 1) & 255
	if (counter & 63) == 0:
		facing = _dir_to_pc(player)
	hspd = (8 * facing) & 255
	step_x_44()                                         # no wall test
	vitals_tick()
	clanked = enemy_shield_clank(player)
	if clanked and (Player.items & 32768) == 0:
		return                                          # :27: no hit, no roll
	gob_2(player)
	if (GmRandom.value(update_idx) & 31) == 0:          # :30
		timer = 63


## Moby_update.gml: straight down (vspd 32 from the spawner) to Link's height, then level.
func _tick_moby(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	if yt >= player.yt:
		hspd = (32 * facing) & 255
		vspd = 0
	go_update_y(0)
	step_x_44()
	if not gob_2(player):
		collide_pc(player)


## Mau_update.gml: up, along, down, along by 32 frames, a bullet every 64 while it faces
## Link; ver 2 crosses over to stay in front of him. It goes on while stunned.
func _tick_mau(player: Player) -> void:
	gob_2(player)
	collide_pc(player)
	counter = (counter + 1) & 255
	if (counter & 63) == 0 and facing == _dir_to_pc(player):
		var m := get_parent()
		if m != null and m.has_method("spawn_enemy_shot"):
			# Mau_init2:15-16: Bullet1 ver 2 (terrain-passing variant)
			m.spawn_enemy_shot("bullet1v2", xl, yt, facing, self)
	if counter & 32:
		vspd = 248 if (counter & 64) else 8      # up leg / down leg (1 px/f)
		go_update_y(0)
	else:
		hspd = (8 * facing) & 255
		step_x_44()
	if ver == 2 and facing == player.x_scale:
		var dist := absi(player.xl - xl)
		if dist >= 24:
			facing = -player.x_scale
			xl = player.xl + dist * player.x_scale


## Moa_udp.gml:8-42 + Moa_draw.gml: two 8x16 halves at x -4 / +4, closing by 1-3 px at low
## speed, swapped and mirrored by direction. tex_a = spr_Moa1 (206), tex_b = spr_Moa2 (207).
## With no CROSS a ver 2 Moa shows only while stunned and as a corpse.
static func draw_moa(on: GameObj, tex_a: Texture2D, tex_b: Texture2D, h: int, up: bool) -> void:
	var left := h >= 128
	var v := (h ^ 255 if left else h) >> 2
	var close := 0
	if v < 6:
		close = -3 if v < 2 else (-2 if v < 4 else -1)
	on.draw_gm(tex_b if left else tex_a, left, Vector2(4 + close, 0), up)
	on.draw_gm(tex_a if left else tex_b, left, Vector2(-4, 0), up)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func _draw() -> void:
	if not udp_shown():
		return
	if kind == Kind.MOA:
		draw_moa(self, _tex_a, _tex_b, udp_hspd, udp_up)
		return
	if udp_tex == null:
		draw_rect(Rect2(0, 0, 16, 16), Color(1, 0.4, 1, 0.8))
		return
	# GM draw: anchor-centred + sprite origin, mirrored about the anchor when
	# facing LEFT (GM xScale = facing_dir; unflipped art faces right).
	draw_gm(udp_tex, udp_flip)
