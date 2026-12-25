class_name EnemyAmbush
extends GameObj
## Air enemies, each tick line by line from its script:
##  ACHE (Ache_update): hangs at its spawn row; when Link comes within 32 px it dives
##    (vspd 64, one less a frame) through an arc back up. In a wide room's first and last
##    256 px it dives all the time. Ver 2 stops 48 frames at the bottom and spits.
##  DEELER (Deeler_update): walks the canopy and drops on a thread; ver 2 lets go at the
##    bottom and hops after Link.
##  BOON (Boon_update): random bursts near the view top, a Rock3 every 32 frames.
##  RA (Ra_update): a sine drift across the view; it comes back in at the side Link walks to.

enum Kind { ACHE, DEELER, BOON, RA }

const ACHEMAN_DUR := 48

var kind: int = Kind.ACHE
var ver := 1
var ww := 16
var hh := 16
var facing := -1
var counter := 0
var timer := 0
var dead := false
var behavior := 0
var proj_kind := ""
var attack_dist := 32
var hang_dist := 94          # Deeler: the row's _Distance ($60) - 2 (Deeler_init2.gml:3-31)
var idle_y := 0              # ache roost / deeler targetY_up
var _ache_timer := 0         # Acheman mid-air pause
var _vspd_change := 2        # ra sine accumulator direction
var _vspd_max := 48
var _boon_ground := -1       # Boon GROUND_Y, taken on its first update

var _tex_a: Texture2D
var _tex_b: Texture2D
static var _web_tex: Texture2D   # Deeler thread link (spr_Deeler_web1)
static var _acheman_tex: Texture2D


static func make(k: int, e: Dictionary, version: int) -> EnemyAmbush:
	var a := EnemyAmbush.new()
	_apply_def(a, EnemyDef.from_json(e), k, version)
	a.attack_dist = int(e.get("attack_dist", 32))   # ambush-only extra
	a.hang_dist = int(e.get("distance", 96)) - 2
	if k == Kind.RA:                                # Ra_init2.gml:2 sprite 243, no _udp script
		a._tex_a = load("res://assets/enemies/spr_Ra2_0.png")
	elif k == Kind.ACHE and _acheman_tex == null:
		_acheman_tex = load("res://assets/enemies/spr_Acheman1_0.png")
	if k == Kind.RA and version >= 2:
		a._vspd_max = 46 if version == 2 else 56
	return a


## Build an air-ambusher from a typed EnemyDef (step 5c). Ambushers are all
## 16px; the def carries the common config, make() the extras.
static func _apply_def(a: EnemyAmbush, d: EnemyDef, k: int, version: int) -> void:
	a.kind = k
	a.ver = version
	a.set_cs_row(4)
	a.oneway_uses_vsub = true
	a.set_vitals(d.hp, d.xp)
	if d.palette != "":
		a.apply_mob_palette(d.palette)
	if d.sprite_a != "":
		a._tex_a = load("res://assets/enemies/%s_0.png" % d.sprite_a)
	if d.sprite_b != "":
		a._tex_b = load("res://assets/enemies/%s_0.png" % d.sprite_b)
	a.proj_kind = d.projectile
	a.ogr = 0
	a.death_body_size = Vector2i(16, 16)


## GM per-area stat overrides (W3 polish-B): the <Enemy>_init2 area switches run
## AFTER the data grid, so this override mirrors that order (both spawn paths
## call set_combat last -- main.gd:2207/:2902). Tables: dl_HP idx $00 -> 0,
## $08 -> 12 (init_data_hp.gml); dl_XP idx $00 -> 0, $05 -> 5, $0A -> 10
## (init_data_xp.gml).
func set_combat(nm: String, version: int) -> void:
	super(nm, version)
	if kind == Kind.ACHE and ver == 1:
		# Ache_init2.gml:27-50 (ver 1 only):
		#   EastA: ATTACK_LEVEL $02, XP_IDX $05 -> 5
		#   TownA: ATTACK_LEVEL $03, HP_IDX $00 -> hp 0 (dies to any hit),
		#          XP_IDX $00 -> 0, RESPAWN_TYPE $00, DROP_BITS $00
		match GameObj.area_prefix:
			"EastA":
				attack_level = 2
				xp_award = 5
			"TownA":
				attack_level = 3
				set_vitals(0, 0)
				respawn_type = 0
				drop_class = 0
	elif kind == Kind.DEELER:
		# Deeler_init2.gml:58-84:
		#   v1 EastA: ATTACK_LEVEL $03, HP_IDX $08 -> 12, XP_IDX $05 -> 5
		#   v2 EastA: HP_IDX $08 -> 12, XP_IDX $0A -> 10
		if GameObj.area_prefix == "EastA":
			if ver == 1:
				attack_level = 3
				set_vitals(12, 5)
			elif ver == 2:
				set_vitals(12, 10)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	idle_y = (py >> 3) << 3
	position = Vector2(xl, yt)


func _shoot(pk: String, sx: int, sy: int, dir: int) -> Projectile:
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot") or pk == "":
		return null
	return m.spawn_enemy_shot(pk, sx, sy, dir, self)


## GameObject_create.gml:48-49. A Boon faces the way its hspd points (Boon_update.gml:11).
func take_create_dir(player: Player) -> void:
	super(player)
	facing = create_dir                      # GameObject_create.gml:48-49
	hspd = (8 * create_dir) & 255


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		match kind:
			Kind.ACHE:
				_tick_ache(player)
			Kind.DEELER:
				_tick_deeler(player)
			Kind.BOON:
				_tick_boon(player)
			Kind.RA:
				_tick_ra(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _dir_to_pc(player: Player) -> int:       # dir_to_pc.gml
	return 1 if xl < player.xl else -1


## Which way the Ache dives (Ache_update.gml:22-40): 1 right, 2 left, 0 not now.
func _ache_dive(player: Player) -> int:
	var x := xl + 8
	var pages := (GmView.cam_xr_max() - GmView.cam_xl_min()) >> 8
	var page := (xl >> 8) - (GmView.cam_xl_min() >> 8)
	# goDist1.gml
	var dist := ((player.xl & 255) + (~(xl & 255) & 255)
		+ (1 if player.xl >= 0 and player.xl <= 7 else 0)) & 255
	var near := ((dist + attack_dist) & 255) < ((attack_dist << 1) & 255)
	var wide := pages > 2
	var inner := not wide or (page != 0 and page != pages - 1)
	var side := 0
	if absi(x - GmView.cam_xl_min()) < 128:
		side = 1
	if absi(x - GmView.cam_xr_max()) < 128:
		side = 2
	if not inner:                             # _A1: no distance test at all
		return 1 if page == 0 else 2
	if near and (wide or side == 0):          # _A2
		return 1 if GmRandom.value(update_idx) & 1 else 2
	if near and side == (1 if player.xl > xl else 2):   # _A3: dir8b(pc.x - x)
		return side
	return 0


## Ache_update.gml: hang -> dive through an arc -> hang; Acheman stops and spits.
func _tick_ache(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	if ver == 2 and _ache_timer > 0:
		_ache_timer -= 1
		if _ache_timer == (ACHEMAN_DUR >> 1):
			var pr := _shoot(proj_kind, xl, yt + 2, facing)
			if pr != null:
				# Ache_init2.gml:13 projectile_VER = 2 -> the apex fireball
				# carries the ver-2 crackle (update_Fireball1.gml:3)
				pr.proj_ver = 2
		facing = _dir_to_pc(player)
	else:
		if behavior == 0:
			facing = _dir_to_pc(player)
			var dive := _ache_dive(player)
			if dive != 0 and (not harmless or (GameObj.gcounter0 & 127) == 0):
				hspd = (8 * (1 if dive == 1 else -1)) & 255
				vspd = 32 if harmless else 64
				behavior = 1
		if behavior != 0:
			step_x_44()
			vspd = (vspd - 1) & 255
			if vspd == 0:
				_ache_timer = ACHEMAN_DUR
			go_update_y(0)
			if yt < idle_y:
				yt = idle_y
				vspd = 0
				behavior = 0
	if not gob_2(player):
		collide_pc(player)


## Deeler_update.gml. counter: 0 walks, 1 drops, 2 climbs, 128 off its thread (ver 2).
func _tick_deeler(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	collide_pc(player)                        # last frame's touch
	var rnd := GmRandom.value(update_idx)
	if counter < 128:
		facing = _dir_to_pc(player)
		# :14 _IN_DIST_ATK = (abs(pc.x - x) + DC91_carry(id)) < (64 + ww_);
		# DC91_carry.gml: xl < pc.x - 8 || (pc.x - 8 < 0 && xl >= 0)
		var pcx := player.xl + (Player.WW >> 1)
		var carry := 1 if (xl < pcx - 8 or (pcx - 8 < 0 and xl >= 0)) else 0
		var in_dist := (absi(pcx - (xl + (ww >> 1))) + carry) < (64 + (ww >> 1))
		if counter != 0 or (in_dist and (rnd & 31) == 0 and go_ocs() == 0):
			if counter == 0:
				counter = 1
			var target_y := idle_y if counter == 2 else idle_y + hang_dist
			if yt == target_y and counter == 2:
				counter = 0                # back at the canopy
			else:
				var at_end := yt == target_y or (cs & 4) != 0
				if at_end:
					counter = 2
				if ver == 2 and at_end:
					counter = 128          # detach!
					hspd = 0
					vspd = 32
					timer = 32
				else:
					vspd = 240 if counter == 2 else 32
					if not (cs & 4) or counter == 2:
						go_update_y(0)
		else:
			hspd = (8 * facing) & 255
			if not (cs & 3):
				step_x_44()
		go_cs()
		gob_2(player)
	if counter & 128:                       # v2 detached hopper
		if timer == 0:
			timer = 64 | (rnd & 63)
			facing = _dir_to_pc(player)
			hspd = (32 * facing) & 255
			vspd = 232 | (rnd & 7)
		if not (cs & 3):
			step_x_44()
		go_update_y(0)
		vspd = (vspd + 1) & 255
		go_cs()
		if cs & 8:
			vspd = 1
		gob_2(player)
		if cs & 4:
			solid_clip_correction(0)
			vspd = 0
			hspd = 0


## Boon_update.gml: hovers near the view top in random bursts.
func _tick_boon(player: Player) -> void:
	# :1-9: the rock leaves with last frame's facing, stunned or not
	if (yt & 255) < 128 and (GameObj.gcounter1 & 31) == 0:
		var p := _shoot(proj_kind, xl, yt, facing)
		if p != null:
			p.hspd = 0
			p.vspd = 0
	facing = byte_dir(hspd)
	if stun_timer > 0:
		gob_2(player)
		return
	gob_2(player)
	collide_pc(player)
	facing = _dir_to_pc(player)
	var reset_y := GmView.yt - (hh >> 1)                     # :21 viewYT() - hh_
	var ground_y := _boon_ground_y()
	if counter == 0:
		# :24 set_xy(g.view_xl_og + rand() + 8, ..): the origin is xl + 8
		xl = view_xl_og(player.xl + 8) + GmRandom.value(update_idx)
		yt = reset_y - (hh >> 1)                             # set_xy takes the centre
		behavior = 0
		counter = 1
		timer = 32
	else:
		if not GmView.ocs_hv2(go_ocs()):                     # :31
			counter = 0
		if timer == 0:
			var rnd := GmRandom.value(update_idx)  # :37 _RAND = rand()
			timer = (rnd & 15) | 8
			behavior = rnd & 3
		if yt >= (ground_y - 32) or yt >= (GmView.yb() - 48) or yt <= (reset_y + 80):
			if cur_hp > 0:                       # :71 the explosion keeps its timer
				timer = 0
			vspd = 32
			go_update_y(0)
		elif behavior & 2:
			hspd = (32 * (1 if (behavior & 1) else -1)) & 255
			step_x_44()
		else:
			vspd = (32 * (-1 if (behavior & 1) else 1)) & 255
			go_update_y(0)


## Boon_init2.gml:10-11 GROUND_Y: from rm_h - 24 scan UP for a surface in the
## spawn column, else rm_h - 24. Taken once, at creation.
func _boon_ground_y() -> int:
	if _boon_ground < 0:
		var from := GmView.rm_h - 24
		_boon_ground = GameObj.get_ground_y(solid, solid_w, solid_h,
			xl + (ww >> 1), from, -1, from)
	return _boon_ground


## Ra_init2.gml:27-41: one that would stand in view while Link walks into the room starts
## outside it, past the far side, and the view counts as at the edge he comes from.
func ra_init2(player: Player) -> void:
	if kind != Kind.RA or not GameObj.pc_unplaced or not (player.entry_side & 3) \
			or xl + ww <= GmView.xl or xl >= GmView.xr():
		return
	hspd = 0
	vspd = 0
	xl = GmView.xl - 24 if player.entry_side & 1 else GmView.xr() + 8
	GmView.view_at_rm_edge = player.entry_side & 3


## Ra_update.gml.
func _tick_ra(player: Player) -> void:
	var in_view := GmView.ocs_h1(go_ocs())
	var edge := GmView.view_at_rm_edge & 3
	if not in_view:
		_ra_enter(player, edge)
	if not in_view and edge != 0:
		return
	if stun_timer == 0:
		vspd = (vspd + _vspd_change) & 255
		if vspd == ((_vspd_max * signi(_vspd_change)) & 255):
			_vspd_change = -_vspd_change
		go_update_y(0)
		step_x_44()
	var seen := in_view and GmView.ocs_v1(go_ocs())           # :22, as its step began
	var stunned := stun_timer > 0
	if not gob_2(player) and not stunned:
		collide_pc(player)
	can_draw = seen


## Ra_update_1a.gml: in at the view side Link heads for, a little above him; at a room
## edge it waits outside the far side instead.
func _ra_enter(player: Player, edge: int) -> void:
	var yoff := 48 if ver == 3 else (36 if ver == 2 else 32)     # SPAWN_YOFF
	var dir := player.hspd_dir
	if edge != 0:
		dir = 1 if edge & 2 else -1
	var x := GmView.xr() - 8 - 1 if dir > 0 else GmView.xl + 8
	x += 1 if yoff <= (player.yt & 255) else 0
	if edge != 0:
		x = GmView.xc() + ((GmView.w >> 1) + 16) * dir
	xl = x - 8
	yt = player.yt - yoff
	facing = _dir_to_pc(player)
	hspd = ((24 if ver >= 2 else 16) * facing) & 255
	vspd = 0
	_vspd_change = 2


# What the udp scripts set
var udp_tex: Texture2D
var udp_flip := false
var udp_vflip := false          # yScale -1
var udp_yoff := 0               # draw_yoff
var udp_web: Array = []         # Deeler: dl_Web_y, in the room


func udp() -> void:
	udp_flip = facing < 0                     # GO_udp_1.gml
	udp_tex = _tex_a
	udp_vflip = false
	udp_yoff = 0
	udp_web = []
	match kind:
		Kind.ACHE:                            # Ache_udp.gml: upside down at rest
			if ver == 2 and _ache_timer > 0:
				udp_tex = _acheman_tex
				udp_yoff = 10
			else:
				if behavior != 0 and GameObj.gcounter1 & 8:
					udp_tex = _tex_b
				udp_vflip = behavior == 0
		Kind.DEELER:                          # Deeler_udp.gml
			udp_flip = (GameObj.gcounter1 & 8) != 0
			udp_vflip = counter == 0
			if counter & 128:
				udp_yoff = 2
			elif yt > idle_y:
				# :17-36 three links from targetY_up, a third of its fall apart, half a gap
				# lower on even frames
				@warning_ignore("integer_division")
				var sep := ((yt - idle_y) / 3) & 255
				var wy := idle_y + 1 + (0 if GameObj.gcounter1 & 1 else sep >> 1)
				udp_web = [wy, wy + sep, wy + 2 * sep]
		Kind.BOON:                            # Boon_udp.gml: GOB_udp_1(1)
			if GameObj.gcounter1 & 1:
				udp_tex = _tex_b


func _draw() -> void:
	if not udp_shown():
		return
	if _web_tex == null:
		_web_tex = load("res://assets/enemies/spr_Deeler_web1_0.png")
	for y in udp_web:                         # Deeler_draw.gml
		draw_gm(_web_tex, false, Vector2(0, int(y) - position.y - _anchor().y - draw_y))
	if _tex_a == null:
		draw_rect(Rect2(0, 0, ww, hh), Color(1, 0.3, 0.3, 0.8))
		return
	draw_gm(udp_tex, udp_flip, Vector2(0, udp_yoff), udp_vflip)


## update_view_og.gml:3 g.view_xl_og = clamp(pc.x - 128, cam_xl_min(),
## cam_xr_max() - 256). GM clamp returns the max bound when min > max
## (narrow rooms), so min-then-max explicitly.
static func view_xl_og(pc_x: int) -> int:
	return mini(maxi(pc_x - 128, GmView.cam_xl_min()), GmView.cam_xr_max() - 256)
