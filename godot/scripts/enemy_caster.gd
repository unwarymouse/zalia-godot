class_name EnemyCaster
extends GameObj
## Faithful thrower/caster AIs from the decompiled GML:
##  GUMA (Guma_update): paces +-0.5 px/f on a 64-frame square wave, hops every
##    256 frames, lobs a Bolo arc on its 32-frame windows; re-aims every 16f.
##  DOOMKNOCKER (Doomknocker_update): same pacing, throws a RETURNING Mace2
##    every 128 frames; faces the player every frame.
##  MAGO (Mago_update): teleporting flame mage -- fades in, casts a Flame1
##    along the ground (hspd 12), fades out, blinks to a new spot. Vulnerable
##    only while solid.
##  WIZARD (Wizard_update): teleporting wizzrobe -- fades in, looses an
##    SoundWave (shield-blockable; REFLECT returns it), vanishes, reappears
##    elsewhere. Vulnerable only
##    while solid.

enum Kind { GUMA, DOOMKNOCKER, MAGO, WIZARD }

const VSPD_GRAV := 2


var kind: int = Kind.GUMA
var ver := 1
var ww := 16
var hh := 32
var facing := -1
var counter := 0
var timer := 0
var dead := false
var behavior := 0
var proj_kind := ""

var _tex_a: Texture2D
var _tex_b: Texture2D
static var _dk_tex := {}       # Doomknocker arm/legs1/legs2 layers
static var _guma_arm: Texture2D    # Guma throw-wind-up arm (Guma_udp)


## GM object behind each Kind (combat.json objects = GameObjectData_Create rows;
## main._make_enemy dispatches GumaA / DoomA / WizaA / MagoA here).
const GM_NAME := {Kind.GUMA: "GumaA", Kind.DOOMKNOCKER: "DoomA",
	Kind.MAGO: "MagoA", Kind.WIZARD: "WizaA"}


static func make(k: int, e: Dictionary, version: int) -> EnemyCaster:
	var c := EnemyCaster.new()
	_apply_def(c, EnemyDef.from_json(e), k, version)
	# GO_set_prop_values.gml:3-4 BodyHB_idx from the object's data row at
	# create (main's later set_combat re-reads the same row)
	c.body_hb_idx = int(CombatData.obj(str(GM_NAME[k]), version).get("body_hb", 0))
	if k == Kind.MAGO or k == Kind.WIZARD:
		c.counter = 0                         # counts DOWN: 0 -> 255 on the first update
	if k == Kind.GUMA and _guma_arm == null:
		_guma_arm = load("res://assets/enemies/spr_Guma_arm_0.png")
	if k == Kind.DOOMKNOCKER and _dk_tex.is_empty():
		# Doomknocker_init2/udp layer set (body1 stays in _tex_a)
		_dk_tex = {
			"arm": load("res://assets/enemies/spr_Doomknocker_arm1_0.png"),
			"legs1": load("res://assets/enemies/spr_Doomknocker_legs1_0.png"),
			"legs2": load("res://assets/enemies/spr_Doomknocker_legs2_0.png"),
		}
	return c


## Build a caster from a typed EnemyDef (step 5c). body_size selects the
## 16/32 CS sensor row (like the ground/jumper families).
static func _apply_def(c: EnemyCaster, d: EnemyDef, k: int, version: int) -> void:
	c.kind = k
	c.ver = version
	c.hh = d.body_size
	c.set_cs_row(30 if k == Kind.GUMA or k == Kind.DOOMKNOCKER else 5)
	c.oneway_uses_vsub = true
	c.set_vitals(d.hp, d.xp)
	if d.palette != "":
		c.apply_mob_palette(d.palette)
	if d.sprite_a != "":
		c._tex_a = load("res://assets/enemies/%s_0.png" % d.sprite_a)
	if d.sprite_b != "":
		c._tex_b = load("res://assets/enemies/%s_0.png" % d.sprite_b)
	c.proj_kind = d.projectile
	c.ogr = 0
	c.death_body_size = Vector2i(c.ww, c.hh)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func _shoot(pk: String, sx: int, sy: int, dir: int) -> Projectile:
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot") or pk == "":
		return null
	return m.spawn_enemy_shot(pk, sx, sy, dir, self)


## GameObject_create.gml:48. Guma throws by it until its first turn.
func take_create_dir(player: Player) -> void:
	super(player)
	facing = create_dir


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		match kind:
			Kind.GUMA:
				_tick_guma(player)
			Kind.DOOMKNOCKER:
				_tick_doomknocker(player)
			Kind.MAGO:
				_tick_mago(player)
			Kind.WIZARD:
				_tick_wizard(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _dir_to_pc(player: Player) -> int:       # dir_to_pc.gml
	return 1 if xl < player.xl else -1


## Guma_update.gml: square-wave pace, hop, timed throws.
func _tick_guma(player: Player) -> void:
	if GameObj.gcounter1 == 0:
		vspd = 208
	if counter < 216 and (counter & 31) == 0:
		behavior = (behavior + 1) & 255
		timer = 15
	if timer == 1:
		var p := _shoot(proj_kind, xl, yt, facing)
		if p != null:
			behavior = 1                      # its bolo has 16 and 213 from Projectile.make (Guma_update.gml:15-16)
	hspd = 248 if (counter & 64) else 8
	go_update_y(VSPD_GRAV)
	counter = (counter + 1) & 255
	go_cs()
	if cs & 4:
		go_land()
	go_vspd_update1()
	gob_1(true)
	go_cs()
	if not (cs & 3):
		step_x_44()
	go_cs()
	gob_2(player)
	collide_pc(player)
	if (GameObj.gcounter1 & 15) == 0:
		facing = _dir_to_pc(player)


## Doomknocker_update.gml.
func _tick_doomknocker(player: Player) -> void:
	if (counter & 127) == 0:
		timer = 16
	if timer == 1:
		var p := _shoot(proj_kind, xl, yt, facing)
		if p != null:
			p._counter = 64                   # mace turnaround
	hspd = 248 if (counter & 64) else 8
	if GameObj.gcounter1 == 0:
		vspd = 208
	go_update_y(VSPD_GRAV)
	gob_1(true)
	go_cs()
	if not (cs & 3):
		step_x_44()
	go_cs()
	gob_2(player)
	collide_pc(player)
	if cs & 4:
		go_land()
		counter = (counter + 1) & 255
	go_vspd_update1()
	facing = _dir_to_pc(player)


## Mago_update.gml: 255..224 fade-in / 223..192 solid+cast / 191..160 fade-out /
## 159..0 gone; teleport at 0. The stun counts only on the frames that draw.
func _tick_mago(player: Player) -> void:
	facing = _dir_to_pc(player)
	counter = (counter - 1) & 255
	if counter >= 224:
		if counter & 1:
			vitals_tick()
	elif counter >= 192:
		if counter == 208 and proj_kind != "":   # ATK_CUE($D2) - 2 (Mago_init2:13)
			# mod_MAGO_ADJ1 ships 1: x = its centre + 4 * facing
			# (Mago_update.gml:16-22), y = its feet - 16
			var p := _shoot(proj_kind, xl + (4 * facing), yt + hh - 16, facing)
			if p != null:
				p.hspd = (12 * facing) & 255
		gob_2(player)
		collide_pc(player)
	elif counter >= 160:
		if (counter & 1) == 0:
			vitals_tick()
	else:
		stun_timer = 0
		if counter == 0:
			# Mago_update.gml:45 _RAND = rand() (the :56 irandom re-roll is
			# under mod_MAGO_ADJ2, which ships 0: init_mod_control_props.gml:154)
			# counter stays 0: the next update makes it 255 (:2)
			xl = mago_teleport_x(GmRandom.value(update_idx), player.xl + 8, _mago_is_solo())


## Mago teleport target (Mago_update.gml:120-139), returning the new xl:
##   var _RAND = rand();  var _x = g.view_xl_og + _RAND + ww_;   // ww_ = 8
##   if (g.mod_MAGO_ADJ3 && _RAND&$1 && instance_number(object_index)==1)
##   {   _x = clamp(_x, pc.x-$30, pc.x+$30);  _x = clamp(_x, ww_, g.rm_w-ww_); }
##   set_xy(id, _x, _y);   // _y = y: mod_MAGO_ADJ2 ships 0 (:404) -> no ground scan
## mod_MAGO_ADJ3 ships 1 (init_mod_control_props.gml:409-411). View-anchored,
## NOT pc-centred: g.view_xl_og = clamp(pc.x-128, cam_xl_min, cam_xr_max-256). On the unclamped path the
## +ww_ / -ww_ (centre->xl) terms cancel: xl = view_xl_og + rand byte.
## view_xl_og is update_view_og.gml:3 clamp(pc.x - 128, cam_xl_min(),
## cam_xr_max() - 256) (EnemyAmbush.view_xl_og); g.rm_w = GmView.rm_w.
func mago_teleport_x(rnd: int, pc_x: int, solo: bool) -> int:
	var cx := EnemyAmbush.view_xl_og(pc_x) + rnd + 8   # Mago_update.gml:46
	if solo and (rnd & 1):
		cx = mini(maxi(cx, pc_x - 48), pc_x + 48)      # :50 _DIST 48 (GM clamp: max wins)
		cx = mini(maxi(cx, 8), GmView.rm_w - 8)        # :51 clamp(_x, ww_, g.rm_w - ww_)
	return cx - 8


## Mago_update.gml:48 instance_number(object_index) == 1: one that is dying is still there.
## Off-tree (headless probe construction) counts as solo.
func _mago_is_solo() -> bool:
	if not is_inside_tree():
		return true
	var n := 0
	for e in get_tree().get_nodes_in_group("enemies"):
		if e is EnemyCaster and (e as EnemyCaster).kind == Kind.MAGO \
				and not e.is_queued_for_deletion():
			n += 1
	return n <= 1


## Wizard_update: 255..192 fade-in / shot at 176 / solid while counter&128 /
## 127..64 fade-out / teleport below 64.
func _tick_wizard(player: Player) -> void:
	behavior = 0
	facing = _dir_to_pc(player)
	counter = (counter - 1) & 255
	if counter >= 192:
		if counter & 1:
			vitals_tick()
		return
	if counter == 176 and proj_kind != "" \
			and GmView.ocs(xl + (ww >> 1), yt + (hh >> 1), ww, hh) == 0:   # Wizard_update.gml:12
		var p := _shoot(proj_kind, xl + 13 if facing > 0 else xl - 6, yt + 16, facing)
		if p != null:
			p._counter = 1 if facing > 0 else 2     # 1 + !facing_dir
	if counter & 128:
		behavior = 1
		gob_body_1a(player)                    # no sword test: only his own spell kills him
		collide_pc(player)
		vitals_tick()
	elif counter >= 64:
		if (counter & 1) == 0:
			vitals_tick()
	else:
		stun_timer = 0
		counter = 0
		xl = wizard_teleport_x(-1, player)            # -1: draw irandom(_W) (Wizard_update.gml:69)


## Wizard teleport CASE 2 -- the SHIPPED default (mod_Wizard_TELEPORT_AREA is
## assigned 0, then 1, then 2; last write wins, init_mod_control_props.gml:
## 414-416). Wizard_update.gml:84-91 verbatim:
##   var _PAD = PAGE_W>>2;                             // 64
##   var _x = max(cam_xl_min()+_PAD, g.view_xl_og);
##   var _W = min(_x+PAGE_W, cam_xr_max()-_PAD) - _x;  // <=256 window
##   _x += irandom(_W);  set_xy(id, _x,y);  prevent_spawn_in_pc(id);
## cam_xl_min/cam_xr_max (cam_xl_min.gml / cam_xl_max.gml): 0 / rm_w for
## scrolling rooms; centre-locked rm_w_-240 / rm_w_+240 when rm_w < viewW()=480
## or the room view is locked (view_lock_rm & 3).
## Returns the new xl (= GM centre-x minus ww_(8)). Replaces the old
## pc-relative [pc-176, pc+79] approximation.
func wizard_teleport_x(rnd: int, player: Player) -> int:
	# Wizard_update.gml:66-68 case 2: cam_xl_min / cam_xr_max (cam_xl_min.gml,
	# cam_xr_max.gml via GmView) and g.view_xl_og (update_view_og.gml:3)
	var wx := maxi(GmView.cam_xl_min() + 64, EnemyAmbush.view_xl_og(player.xl + 8))
	var w := mini(wx + 256, GmView.cam_xr_max() - 64) - wx
	if w > 0:
		# irandom(_W): 0.._W inclusive on the ENGINE rng; `rnd` >= 0 is a
		# probe-pinned draw
		wx += (rnd % (w + 1)) if rnd >= 0 else GmEngineRng.irandom(w)
	# prevent_spawn_in_pc.gml: body overlap -> x = pc.x + (ww_+8)*sign_(x-pc.x)
	# (sign_(0) = -1 -> displaced LEFT when dead-centred); Wizard ww_ = 8 ->
	# the displacement literal is 16 from the PC centre.
	var pc_x: int = player.xl + 8
	if Rect2(wx - 8, yt, 16, hh).intersects(player.body_box()):
		wx = pc_x + 16 * (1 if wx > pc_x else -1)
	return wx - 8


# What the udp scripts set
var udp_flip := false
var udp_tex: Texture2D
var udp_legs: Texture2D         # Doomknocker
var udp_arm := false
var udp_arm_x := 0              # Arm_xoff


## Guma_udp.gml, Doomknocker_udp.gml, Mago_udp.gml, Wizard_udp.gml. The two casters fade
## because their scripts skip update_EF11 on every other frame, and are gone without it.
func udp() -> void:
	udp_flip = facing < 0
	udp_tex = _tex_a
	var stride := (cs & 4) != 0 and (GameObj.gcounter1 & 16) != 0
	match kind:
		Kind.GUMA:
			if stride:
				udp_tex = _tex_b
			udp_arm = gm_timer(timer) > 0
			udp_arm_x = -4 * facing
		Kind.DOOMKNOCKER:
			udp_legs = _dk_tex.legs2 if stride else _dk_tex.legs1
			udp_arm = gm_timer(timer) > 0
			udp_arm_x = -4 * facing
		Kind.MAGO:
			if counter <= 210:                    # ATK_CUE $D2
				udp_tex = _tex_b
		Kind.WIZARD:
			if counter >= 192:
				udp_tex = _tex_b


func _draw() -> void:
	if not udp_shown():
		return
	if _tex_a == null:
		draw_rect(Rect2(0, 0, ww, hh), Color(1, 0.3, 0.3, 0.8))
		return
	# Guma_draw.gml, Doomknocker_draw.gml: the arm behind, the legs, the body on top
	if udp_arm:
		draw_gm(_guma_arm if kind == Kind.GUMA else _dk_tex.arm, udp_flip, Vector2(udp_arm_x, 0))
	if udp_legs != null:
		draw_gm(udp_legs, udp_flip)
	# GM draw: anchor-centred + sprite origin, mirrored about the anchor when
	# facing LEFT (GM xScale = facing_dir; unflipped art faces right).
	draw_gm(udp_tex if udp_tex != null else _tex_a, udp_flip)
