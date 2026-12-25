class_name EnemyBlaze
extends GameObj
## GM Blaze (Blaze_update / Blaze_init1-2). A fire hazard with three quest-1
## forms selected by `ver`:
##   ver 1 (18 rows): a small flame that settles on the floor and burns on
##     contact (hp 1). Falls under a light +1/f gravity, bounces once on a hard
##     landing, then sits.
##   ver 2 (7 rows): abilities&8 -- HOPS toward the PC (hspd_jump 16, vspd_jump
##     229 = up) on the DUR_DELAY_JUMP cadence, dropping a harmless EMBER KID at
##     its feet each hop that lingers DUR_KID 64 frames (dg_kids).
##   ver 6 (17 rows): a flame of the row's _Size that stays put. Sizes 2 and 3 push
##     Link back and go out when stabbed; size 1 is only for show.
## vers 3/4/5 (torch/effect flames) have no quest-1 spawns -- deferred.

const HSPD_JUMP := 16
const VSPD_JUMP := 229          # 4.4 byte: up ~1.7 px/f
const VSPD_MAX := 112
const DUR_DELAY_JUMP := 128
const DUR_KID := 64
const KID_CUE1 := 24            # Blaze_init2.gml ver 2: (DUR_KID >> 3) * 3

var ver := 1
var ww := 8                       # spr_Flame1 (init_vars_go_1a.gml:7); make() has the other pictures
var hh := 16
var facing := -1
var dead := false
var hops := false               # ver 2
var size := 2                   # ver 6
var timer := 0                  # jump-delay countdown
# `ogr` is inherited from GameObj (0 landed-ready / 1 just-jumped / 2 fell off)
var _kids: Array = []           # ember trails: [{"t":int,"x":int,"y":int}]
var _tex: Texture2D
var _kid_tex: Texture2D


static func make(e: Dictionary, version: int) -> EnemyBlaze:
	var b := EnemyBlaze.new()
	b.ver = version
	b.set_cs_row(6)
	b.oneway_uses_vsub = true
	b.hops = version == 2
	if version == 6:
		b.size = clampi(int(e.get("size", 2)), 1, 3)     # the row's _Size
		b.set_vitals(1, 0)                               # HP / XP rows 1 and 0
	else:
		b.set_vitals(int(e.get("hp", 1)), int(e.get("xp", 2)))
	# HostileFire_init_1 colours versions 1 and 2; the others keep the table's (GameObjectData_Create.gml:1014-1019)
	var pal: String = {2: "ORG", 6: "BLU"}.get(version, "RED")
	b.pal_override = pal
	b.apply_mob_palette(pal)
	b.death_body_size = Vector2i(16, 16)
	b.z_index = 48
	# Blaze_init2.gml:4-24 by version, :55-63 by size
	var art := "spr_Flame1"
	if version == 5 or (version == 6 and b.size == 1):
		art = "spr_Flame_Small_1b"
		b.hh = 8                                     # GO_sprite_init: as large as its picture
	elif version == 3 or (version == 6 and b.size == 3):
		art = "spr_Fire_1a_2"
		b.ww = 16
	b._tex = load("res://assets/enemies/%s_0.png" % art)
	if version == 2:
		b._kid_tex = load("res://assets/enemies/spr_Flame_Small_1a_0.png")  # SPR_KID 592
	return b


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


## Blaze_init2.gml:130 -- the ver-6 (Old Kasuto stationary sized flame) case
## overrides the data-grid tier to 0 (contact = knockback only, no HP loss).
## GM runs init2 after the data grid, so apply after super() (which loads the
## combat.json per-ver value: ver1/2=3, ver3/4=2, ver5=0, ver6 data=2->0 here).
func set_combat(nm: String, v: int) -> void:
	super(nm, v)
	if ver == 6:
		attack_level = 0
		body_hb_idx = [86, 48, 1][size - 1]


func take_create_dir(player: Player) -> void:
	super(player)
	if ver == 2:                                 # Blaze_init2.gml stops only the others
		hspd = (8 * create_dir) & 255


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		if ver == 6:
			_tick_static(player)
		else:
			_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


## Blaze_update.gml, vers 1 and 2. No stun stops it.
func _tick_live(player: Player) -> void:
	go_cs()
	_tick_kids(player)                           # :2-20, before this update's drop
	gob_2(player)
	if cs & 4:
		solid_clip_correction(1 if vspd != 0 and vspd < 128 else 0)
		if vspd > 14:                            # a hard landing (or a rise): it bounces
			if abs8b(hspd) == HSPD_JUMP:
				hspd = (hspd >> 1) | (hspd & 128)
			yt -= 1
			vspd = 241 if vspd > 48 else 248
		else:
			hspd = 0
			vspd = 0
			if hops and timer == 0 and ogr == 0:
				hspd = (HSPD_JUMP * (1 if xl + (ww >> 1) < player.xl + (Player.WW >> 1) else -1)) & 255
				vspd = VSPD_JUMP
				_drop_kid()
				ogr = 1
			else:
				if hops and ogr != 0:
					timer = DUR_DELAY_JUMP
					if ogr == 2:
						timer -= 32
					elif (GmRandom.value(update_idx) & 3) == 0:
						timer += 32 * (1 if GameObj.gcounter1 & 1 else -1)
				ogr = 0
	else:
		if ogr == 0:
			ogr = 2
		vspd = (vspd + 1) & 255
		if (abs8b(vspd) & 127) >= VSPD_MAX:
			vspd = (VSPD_MAX * (1 if vspd < 128 else -1)) & 255
	if cs & 3 and vspd < 128:
		hspd = 0
	if not (cs & 3):
		step_x_44()
	go_update_y(0)
	collide_pc(player)
	go_vspd_update1()


## Ver 6 (:157-175) never moves. Sizes 2 and 3 run the hit tests; the small one can be
## neither touched nor stabbed.
func _tick_static(player: Player) -> void:
	if size == 1:
		vitals_tick()                            # :160 update_EF11 alone
	else:
		gob_2(player)
	hspd = 0
	collide_pc(player)


## Drop an ember at the flame's feet, (x, yt + hh - 2) with x the CENTRE
## (Blaze_update.gml:53-67). dg_kids holds 3 slots; full = no ember.
func _drop_kid() -> void:
	if _kids.size() >= 3:
		return
	_kids.append({"t": DUR_KID, "x": xl + (ww >> 1), "y": yt + hh - 2})


## Blaze_update.gml:2-20: age the embers. An ember never hurts: a grounded PC
## (!pc.ogr) whose box (pc.x - 6, pc.yt, 12, pc.hh) touches its 4x4 box only
## puts it out.
func _tick_kids(player: Player) -> void:
	var live: Array = []
	for k in _kids:
		k.t -= 1
		if k.t <= 0:
			continue
		if player != null and player.ogr == 0 \
				and Rect2i(int(k.x) - 2, int(k.y) - 2, 4, 4).intersects(
					Rect2i(player.xl + 2, player.yt, 12, player.hh())):
			continue
		live.append(k)
	_kids = live


## Blaze_draw.gml:6: in its last KID_CUE1 (64 >> 3) * 3 = 24 frames an ember is
## skipped while g.counter1 & (ANIM_SPEED 4 >> 1).
func kid_visible(t: int) -> bool:
	return t > 0 and not (t < KID_CUE1 and (GameObj.gcounter1 & 2))


var udp_flip := false


## Blaze_udp.gml:2-9: one unscaled sprite, mirrored on g.counter1 & ANIM_SPEED
func udp() -> void:
	udp_flip = (GameObj.gcounter1 & (8 if ver in [3, 4, 5] else 4)) == 0


func _draw() -> void:
	# Blaze_draw.gml:1-15: the embers behind it come before the can_draw_self test, as they
	# are now, and stay while it dies
	if _kid_tex != null:
		var a := _anchor() + Vector2(0, draw_y) + position
		for k in _kids:
			if kid_visible(int(k.t)):
				# Blaze_draw.gml:12: at (x, y), xscale sign_(!(g.counter1 & 4))
				draw_gm(_kid_tex, (GameObj.gcounter1 & 4) != 0,
					Vector2(int(k.x), int(k.y)) - a)
	if udp_shown():
		draw_gm(_tex, udp_flip)
