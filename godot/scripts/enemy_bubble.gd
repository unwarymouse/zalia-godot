class_name EnemyBubble
extends GameObj
## GM obj 55 Bubble (BubbA) — the ver-bit-flag skeleton bubble
## (Bubble_init2/update/udp/draw). The `ver` field IS a flag bitmask:
##   FAST 2 (2 px/f vs 1), STAB 4 (a stab turns it round — no quest-1 spawns),
##   GIANT 8 (2x2, splits into two FAST bubbles at hp<192), DORMANT 16 (rests
##   on the floor, invincible, until FIRE wakes it), CLING 32 (wall-crawler).
## Movement = a diagonal drift (`_Direction` bitmask) that RICOCHETS off both
## walls (cs) AND the camera-view edges (GM ocs) — the signature Z2 bubble.
## Touch drains 2 MP every other frame (mp_drain). Bubbles are tanky nuisances
## (hp 250-255); the MP drain is the real threat, not the hit.
##
## Port scope: core bubble (base/FAST/GIANT/DORMANT) is faithful. CLING is the
## full dg_cling 9x9 wall-crawl (Bubble_cling_*.gml) — see _tick_cling below.
## DORMANT bubbles now WAKE when Link's FIRE-spell Flame1 touches them
## (Bubble_update:21-42): the flame dies, the bubble gains a random horizontal +
## upward launch, drops its gravity, and becomes a live killable bouncer.

const FAST := 2
const STAB := 4
const GIANT := 8
const DORM := 16
const CLNG := 32
const SPEED1 := 16
const SPEED2 := 32
const GIANT_SPLIT_HP := 192       # dl_HP[27]

# --- CLING (dg_cling wall-crawl subsystem, Bubble_cling_*.gml) -----------
# dg_cling = ds_grid_create(4+4+1, 3+3+3) => 9 cols x 9 rows (cling_init:76).
# Port representation: col-major PackedInt32Array, idx = col*9 + row
# (value-identical to the GM ds_grid; only the used cells are ever written).
const CLG_COLS := 9
const CLG_ROWS := 9
const TID_SOLID1 := 1             # ZALiA.project.gmx:16789 (solid cell bit)
const WALL_PAD := 4               # cling_init:17
const CLG_I1 := 1                 # cling_init:82  _I1 = width-4-4  (corner cols 1-4)
const CLG_I2 := 5                 # cling_init:81  _I2 = width-4    (centre cols 5-8)
const CLG_I3 := 7                 # cling_init:84  _I3 = height-2   (pivot row)

var ver := 1
var ww := 16
var hh := 16
var facing := -1
var dead := false
var is_dormant := false
var is_giant := false
var is_cling := false
var spd_base := 16
var hspd_dir := -1
var vspd_dir := -1
var mp_drain_counter := 0
var stab_changed_dir := false
var _react: Array = []             # dormant: what it answers to once awake
var _split := false
var _flames_override: Array = []     # probe hook (group queries need a tree)
var _aura: Texture2D
var _skull: Texture2D
var _giant_a: Texture2D
var _giant_b: Texture2D
# CLING state. `rotation` is a Node2D built-in (radians) so the GM `rotation`
# 0/1/2/3 skull-orientation counter lives in `_clg_rotation` (cling_init:12).
var _clg := PackedInt32Array()   # dg_cling 9x9 (col*9 + row); allocated in _cling_alloc
static var chain := {}           # the room's chain cells: they crawl along those too
var _clg_direction := 0          # resolved single-bit _direction $1/$2/$4/$8 (cling_init:54)
var _clg_rotation := 0           # GM `rotation`: skull draw 0/1/2/3 (Bubble_draw:8)
var _point_off := 4              # POINT_OFF = ww_ - WALL_PAD (cling_init:18)
var _cling_inited := false       # geometry init runs on first tick (needs solid grid + place)


## `dir_mask` = the _Direction bitmask (1 +x / 2 -x / 4 +y / 8 -y; default 0xA
## = up-left). `pal` = per-spawn palette override, else BLU.
static func make(v: int, dir_mask: int, pal := "") -> EnemyBubble:
	var b := EnemyBubble.new()
	b.ver = v
	b.is_dormant = (v & DORM) != 0
	b.is_giant = (v & GIANT) != 0
	b.is_cling = (v & CLNG) != 0
	b.spd_base = SPEED2 if (v & FAST) else SPEED1
	b.ww = 32 if b.is_giant else 16
	b.hh = 32 if b.is_giant else 16
	b.set_cs_row(12 if b.is_dormant else 4)
	b.body_hb_idx = 34 if b.is_giant else 1
	b.oneway_uses_vsub = true
	# GM bit_dir: &3 -> +x(bit1)/-x(bit2); &12 -> +y(bit4)/-y(bit8)
	var dm := dir_mask if dir_mask != 0 else 0x0A
	b.hspd_dir = _bit_dir(dm & 3)
	b.vspd_dir = _bit_dir(dm & 12)
	b.facing = b.hspd_dir if b.hspd_dir != 0 else -1
	if b.is_dormant:
		b.vspd_grav = 1                          # rests on the floor
	else:
		b.hspd = (b.spd_base * b.hspd_dir) & 255
		b.vspd = (b.spd_base * b.vspd_dir) & 255
	# CLING: _direction is reduced to a SINGLE bit (cling_init:54
	# clamp(bit1st(_direction),1,8)); default $A when unspecified (init2:46).
	# Geometry-dependent attach (snap/probe/decide) runs on first tick in
	# _cling_init once the solid grid + placement are wired.
	if b.is_cling:
		var dm2 := dir_mask if dir_mask != 0 else 0x0A
		b._clg_direction = clampi(_bit1st(dm2), 1, 8)
	var hp_idx := 31 if (b.is_giant or (v & DORM) or (v & CLNG)) else 30
	b.set_vitals(255 if hp_idx == 31 else 250, 0 if b.is_giant else 90)
	# GM Bubble_init2:GO_init_palidx(PI_MOB_BLU) — bubbles are BLU (the data
	# palette RED is overridden in init2). pal_override pins it so the dispatch
	# set_combat doesn't re-apply RED.
	var pcol := pal if pal in ["ORG", "RED", "BLU", "PUR"] else "BLU"
	# _PalcG_ buff: base/FAST/etc get HP 255 + atk 4 (Bubble_init2:end)
	if GameObj.area_prefix == "PalcG" and v in [1, 2, 4, 6, 16, 18, 32, 34]:
		b.set_vitals(255, b.xp_award)
		pcol = "BLU"
	b.pal_override = pcol
	b.apply_mob_palette(pcol, GameObj.dungeon_scene)
	b.death_body_size = Vector2i(b.ww, b.hh)
	b.z_index = 48
	b._aura = load("res://assets/enemies/spr_Aura_1a_%s_0.png" % ("WBR" if v & STAB else "WRB"))
	b._skull = load("res://assets/enemies/spr_Skull_1a_WRB_0.png") if not b.is_dormant \
		else load("res://assets/enemies/spr_Skull_2a_WRB_0.png")
	if b.is_giant:
		b._giant_a = load("res://assets/enemies/spr_GiantBubble1A_0.png")
		b._giant_b = load("res://assets/enemies/spr_GiantBubble1B_0.png")
	return b


static func _bit_dir(v: int) -> int:
	if v & 5:
		return 1
	if v & 10:
		return -1
	return 0


## Bubble_init2.gml:96-113 -- in PalcG the non-cling bubbles get PI_MOB_BLU +
## HP $1F + ATTACK_LEVEL $04 (the "PalcG buff"; make() already applies the HP
## half above). set_combat runs after make() and reloads the data-grid atk 1,
## so re-apply the $04 override here to mirror GM's init2-after-data order.
func set_combat(nm: String, v: int) -> void:
	super(nm, v)
	if GameObj.area_prefix == "PalcG" and ver in [1, 2, 4, 6, 16, 18, 32, 34]:
		attack_level = 4
	if is_dormant:                            # Bubble_init2.gml:115-124
		set_cs_row(12)
		_react = [react_sword, react_proj, react_thunder]
		react_sword = 0
		react_proj = 0
		react_thunder = 0


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func take_create_dir(player: Player) -> void:
	super(player)
	facing = create_dir                      # GameObject_create.gml:48


## Bubble_update.gml.
func tick(player: Player) -> void:
	if not go_begin():
		return
	var struck := shot_hit
	shot_hit = false
	if is_cling and not _cling_inited:        # Bubble_init2.gml:91-94, once it has its walls
		_cling_init()
		_cling_inited = true
	if is_dormant:
		_tick_dormant(player)
	elif player != null and stun_timer > 0:
		gob_2(player)
	elif player != null:
		_tick_live(player, struck)
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_live(player: Player, struck: bool) -> void:
	step_x_44()
	go_update_y(0)
	go_cs()
	if is_cling:
		_cling_update_1a()                    # moves it along the wall instead
	gob_2(player)
	if touching:                              # :56-64: 2 MP on every other frame
		collide_pc(player)
		mp_drain_counter += 1
		if (mp_drain_counter & 1) == 0:
			Player.mp = maxi(0, Player.mp - 2)
	if is_cling:
		return
	if is_giant and cur_hp < _split_hp():
		_do_split()
		return
	if ver & STAB and (_sword_latch or struck):      # cs & 96
		if not stab_changed_dir:
			stab_changed_dir = true
			stun_timer = 0
			if player.behavior == Player.Behavior.STAB_UP:
				vspd = -abs8b(vspd) & 255
				go_update_y(0)
			elif player.behavior == Player.Behavior.STAB_DOWN:
				vspd = abs8b(vspd) & 255
				go_update_y(0)
			else:
				hspd = (abs8b(hspd) if player.x_scale > 0 else -abs8b(hspd)) & 255
				hspd_dir = byte_dir(hspd)
				facing = hspd_dir
				step_x_44()
	else:
		stab_changed_dir = false
	# :130-146: off the view edges, on the `ocs` GOB_update_2 took after the move
	# (the giant on any x sample, the others on their centre), and off solids
	var o := go_ocs()
	if (o & (31 if is_giant else 4)) != 0 or (cs & 3):
		hspd = (256 - hspd) & 255
		hspd_dir = byte_dir(hspd)
		facing = hspd_dir
		step_x_44()
	if not GmView.ocs_v1(o) or (cs & 12):
		vspd = (256 - vspd) & 255
		go_update_y(0)


## Dormant (:1-44): it falls to the floor and lies there, harmless and out of reach,
## until an enemy's Flame1 touches it. Link's own flame is another object (PCProj) and goes
## through it.
func _tick_dormant(player: Player) -> void:
	step_x_44()
	go_update_y(1)
	go_cs()
	if cs & 3:
		hspd = 0
	if cs & 8 and vspd & 128:
		vspd = 0
	if cs & 4:
		go_land()
	if player != null:
		gob_2(player)
	var flames: Array = _flames_override
	if flames.is_empty() and is_inside_tree():
		flames = get_tree().get_nodes_in_group("goc")
	var me := body_box()
	for fl in flames:
		if is_instance_valid(fl) and fl is Projectile and (fl as Projectile).kind == "flame1" \
				and not fl.is_queued_for_deletion() and Torch.hostile_fire_hb(fl).intersects(me):
			_wake()
			fl.queue_free()                      # state = 0
			break


## Bubble_update.gml:21-42.
func _wake() -> void:
	is_dormant = false
	hspd_dir = 1 if GmEngineRng.irandom(1) else -1   # :29 sign_(irandom(1))
	hspd = (spd_base * hspd_dir) & 255
	vspd = (256 - spd_base) & 255
	vspd_grav = 0
	if _react.size() == 3:
		react_sword = _react[0]
		react_proj = _react[1]
		react_thunder = _react[2]
	set_cs_row(4)
	_skull = load("res://assets/enemies/spr_Skull_1a_WRB_0.png")


## Bubble_update.gml:70 asks the table, which the randomizer can draw anew. With an adventure's health it splits at the
## same share of it as the original does of its 255.
func _split_hp() -> int:
	return max_hp * GIANT_SPLIT_HP / 255 if own.has("hp") else StatTables.hp_for(27)


## Bubble_update.gml:66-86: the giant is gone at once (state 0) and leaves two FAST
## bubbles, one from its top left quarter and one from its bottom right.
func _do_split() -> void:
	_split = true
	dead = true                              # state 0 first: its own slot is free
	var host := get_parent()
	if host != null:
		var dh := byte_dir(hspd)
		var dv := byte_dir(vspd)
		var v2 := (ver & STAB) | FAST
		for i in 2:
			var child := EnemyBubble.make(v2, 0x0A)
			child.solid = solid
			child.solid_w = solid_w
			child.solid_h = solid_h
			child.set_combat("BubbA", v2)
			child.hspd = (SPEED2 * dh) & 255
			child.vspd = (SPEED2 * dv if i == 0 else (SPEED2 * dv) ^ 255) & 255
			child.add_to_group("enemies")
			child.add_to_group("spawned")
			if i == 0:
				child.place_px(xl, yt)
			else:
				child.place_px(xl + 16, yt + 16 + (1 if vspd >= 128 else 0))
			if GameObj.gm_slot_register(child, "BubbA"):
				host.add_child(child)
			else:
				child.free()                 # no free slot: GameObject_create returns -4
	queue_free()


# =====================================================================
# CLING wall-crawler (ver bit $20), Bubble_cling_*.gml: updateX/updateY move it
# freely, then cling_update_1a puts it back along the wall; it never splits,
# turns from a stab or ricochets.
# =====================================================================
## dg_cling accessors (col*9 + row). Kept as helpers so the ported GML index
## arithmetic reads 1:1 against Bubble_cling_*.gml.
func _dg(c: int, r: int) -> int:
	return _clg[c * CLG_ROWS + r]

func _dg_set(c: int, r: int, v: int) -> void:
	_clg[c * CLG_ROWS + r] = v


## ds_grid_create + the constant corner-index cross-reference (cling_init:76-96).
## rows 6/8 of the 4 centre columns hold the grid-column of the two flanking
## corners so the crawl can jump "centre -> corner ahead" in one lookup.
func _cling_alloc() -> void:
	_point_off = (ww >> 1) - WALL_PAD            # ww_ - WALL_PAD = 8-4 = 4 (cling_init:18)
	_clg = PackedInt32Array()
	_clg.resize(CLG_COLS * CLG_ROWS)             # resize zero-fills = ds_grid_clear 0
	_dg_set(CLG_I2 + 0, CLG_I3 + 1, CLG_I1 + 3)  # [5,8]=4 RGT-BTM corner (cling_init:86)
	_dg_set(CLG_I2 + 0, CLG_I3 - 1, CLG_I1 + 1)  # [5,6]=2 RGT-TOP corner (cling_init:87)
	_dg_set(CLG_I2 + 1, CLG_I3 + 1, CLG_I1 + 2)  # [6,8]=3 LFT-BTM corner (cling_init:89)
	_dg_set(CLG_I2 + 1, CLG_I3 - 1, CLG_I1 + 0)  # [6,6]=1 LFT-TOP corner (cling_init:90)
	_dg_set(CLG_I2 + 2, CLG_I3 + 1, CLG_I1 + 3)  # [7,8]=4 BTM-RGT corner (cling_init:92)
	_dg_set(CLG_I2 + 2, CLG_I3 - 1, CLG_I1 + 2)  # [7,6]=3 BTM-LFT corner (cling_init:93)
	_dg_set(CLG_I2 + 3, CLG_I3 + 1, CLG_I1 + 1)  # [8,8]=2 TOP-RGT corner (cling_init:95)
	_dg_set(CLG_I2 + 3, CLG_I3 - 1, CLG_I1 + 0)  # [8,6]=1 TOP-LFT corner (cling_init:96)


## Bubble_cling_init: snap to tile grid, seed velocity from the single-bit
## _direction, build the grid, then decide the initial wall attachment.
func _cling_init() -> void:
	_cling_alloc()
	_clg_rotation = 0                            # cling_init:12
	GmEngineRng.irandom(3)                       # :19 _DEFAULT, drawn before the row is read
	# set_xlyt((xl>>3)<<3, (yt>>3)<<3): snap TOP-LEFT to the nearest tile origin
	# (cling_init:57). In centre coords GM re-adds ww_/hh_; the port works in
	# xl,yt so the snap is direct.
	xl = (xl >> 3) << 3
	yt = (yt >> 3) << 3
	# seed velocity (cling_init:62-71). Exactly one of hspd/vspd is non-zero.
	if is_dormant:
		hspd = 0
		vspd = 0
	else:
		hspd = (spd_base * _bit_dir(_clg_direction & 0x3)) & 0xFF
		vspd = (spd_base * _bit_dir(_clg_direction & 0xC)) & 0xFF
	# cling side from spawn "_Data02" (cling_init:99-100). None of the 14 quest-1
	# rows carry it => val(undefined)=0 => cling side starts 0.
	_dg_set(0, 0, 0)                             # cling side
	_dg_set(0, 1, 0)                             # cling side prev (cling_init:102)
	_dg_set(0, 2, -1)                            # colliding sides "not yet determined" (cling_init:104)
	_dg_set(0, 3, -1)                            # colliding sides prev (cling_init:105)
	_cling_update_2a()
	# flush the body flush against whichever centre point already touches a wall
	# (cling_init:111-123). RGT/LFT set x_off; BTM/TOP set y_off (LFT/TOP win).
	var x_off := 0
	if _dg(CLG_I2 + 0, 0) != 0:
		x_off = -(_dg(CLG_I2 + 0, 1) & 7)        # rgt: -(rgt.x & 7)
	if _dg(CLG_I2 + 1, 0) != 0:
		x_off = 7 - (_dg(CLG_I2 + 1, 1) & 7)     # lft: 7-(lft.x & 7)
	var y_off := 0
	if _dg(CLG_I2 + 2, 0) != 0:
		y_off = -(_dg(CLG_I2 + 2, 2) & 7)        # btm: -(btm.y & 7)
	if _dg(CLG_I2 + 3, 0) != 0:
		y_off = 7 - (_dg(CLG_I2 + 3, 2) & 7)     # top: 7-(top.y & 7)
	xl += x_off                                  # set_xy(x+_X_OFF, y+_Y_OFF): centre delta == xl/yt delta
	yt += y_off
	_cling_update_2a()
	# attach decision (cling_init:130-179).
	_dg_set(0, 0, 0)
	if _clg_direction & 0x3:                     # seeded HORIZONTAL -> seek a vertical wall
		if _dg(CLG_I2 + 2, 0) != 0 or _dg(CLG_I2 + 3, 0) != 0:      # BTM or TOP
			_dg_set(0, 0, 0x4 << int(_dg(CLG_I2 + 3, 0) != 0))     # 4 if btm, 8 if top
		if (_dg(CLG_I2 + 0, 0) != 0 and (_clg_direction & 0x1)) \
		or (_dg(CLG_I2 + 1, 0) != 0 and (_clg_direction & 0x2)):   # RGT&right or LFT&left
			_dg_set(0, 0, _clg_direction)
			hspd = 0
			if _dg(CLG_I2 + 2, 0) != 0:
				vspd = (-spd_base) & 0xFF                          # floor below -> crawl up
			else:
				vspd = spd_base & 0xFF                             # crawl down
	else:                                        # seeded VERTICAL -> seek a floor/ceiling
		if _dg(CLG_I2 + 0, 0) != 0 or _dg(CLG_I2 + 1, 0) != 0:     # RGT or LFT
			_dg_set(0, 0, 0x1 << int(_dg(CLG_I2 + 1, 0) != 0))     # 1 if rgt, 2 if lft
		if (_dg(CLG_I2 + 2, 0) != 0 and (_clg_direction & 0x4)) \
		or (_dg(CLG_I2 + 3, 0) != 0 and (_clg_direction & 0x8)):   # BTM&down or TOP&up
			_dg_set(0, 0, _clg_direction)
			vspd = 0
			if _dg(CLG_I2 + 0, 0) != 0:
				hspd = (-spd_base) & 0xFF                          # rgt wall -> crawl left
			else:
				hspd = spd_base & 0xFF                             # crawl right
	_dg_set(0, 1, _dg(0, 0))
	if _dg(0, 0) == 0:
		_cling_update_4a()                       # set rest orientation for the free-drift re-attach


## Bubble_cling_update_2a: refresh the 9 probe points from the current centre,
## record previous, flag solids / chain / off-camera as walls, OR into [#0,4].
func _cling_update_2a() -> void:
	var cx := xl + (ww >> 1)
	var cy := yt + (hh >> 1)
	# where the camera can go; outside it counts as wall (cling_2a:35-38)
	var cam := Rect2i(GmView.cam_xl_min(), GmView.cam_yt_min(),
		GmView.cam_xr_max() - GmView.cam_xl_min(), GmView.cam_yb_max() - GmView.cam_yt_min())
	_dg_set(0, 4, 0)                             # any-point-colliding accumulator
	for i in range(1, CLG_COLS):                 # cols 1..8
		var is_corner := i < CLG_COLS - 4        # cols 1-4 corners, 5-8 centres
		var ib := (i - 1) & 3                    # 0-3
		_dg_set(i, 3, _dg(i, 0))                 # prev colliding
		_dg_set(i, 4, _dg(i, 1))                 # prev x
		_dg_set(i, 5, _dg(i, 2))                 # prev y
		var px := cx
		var py := cy
		if is_corner:
			# 0 top-lft, 1 top-rgt, 2 btm-lft, 3 btm-rgt (cling_2a:27-28).
			# asymmetric -5/+4: the +1 in (POINT_OFF + !(bit)) pushes lft/top to -5.
			px = cx + ((_point_off + int((ib & 1) == 0)) * _sign_(ib & 1))
			py = cy + ((_point_off + int(not (ib > 1))) * _sign_(int(ib > 1)))
		else:
			# 0 rgt, 1 lft, 2 btm, 3 top (cling_2a:32-33)
			var val := (_point_off + (ib & 1)) * _sign_(int((ib & 1) == 0))
			if ib > 1:
				py = cy + val
			else:
				px = cx + val
		_dg_set(i, 1, px)
		_dg_set(i, 2, py)
		var coll := collide_solid_grid(px, py) & TID_SOLID1
		if chain.has(Vector2i(px >> 3, py >> 3)) or not cam.has_point(Vector2i(px, py)):
			coll = TID_SOLID1
		_dg_set(i, 0, coll)
		_dg_set(0, 4, _dg(0, 4) | coll)


## Bubble_cling_update_1a: the crawl FSM. Case A inside-corner 90 turn, Case B
## outside-corner wrap / detach. Exactly one runs per frame (or neither).
func _cling_update_1a() -> void:
	_cling_update_2a()                           # refresh probes (cling_1a:4)
	_dg_set(0, 1, _dg(0, 0))                     # cling side prev (cling_1a:17)
	var move_dir := _byte_bit_dir(hspd, vspd)    # $0/$1/$2/$4/$8 (cling_1a:20)
	var idx := _bitNum(move_dir) - 1             # 0=RGT 1=LFT 2=BTM 3=TOP (cling_1a:26)
	if _dg(CLG_I2 + idx, 0) != 0:
		# --- Case A: leading centre hit a wall -> inside corner (cling_1a:29-94) ---
		var idx3 := 0                            # RGT/LFT perpendicular pair...
		if idx < 2:
			idx3 = 2                             # ...or BTM/TOP if moving horizontally
		idx3 += CLG_I2
		var new_dir := -_sign_(_dg(idx3, 0))
		if _dg(idx3, 0) == 0 and _dg(idx3 + 1, 0) == 0:
			new_dir = _sign_(GmEngineRng.irandom(1))   # cling_1a:18 sign_(irandom(1)) (engine rng)
		var idx3b := 1 + signi(move_dir & 0xC)   # 1: use probe.x, 2: use probe.y (cling_1a:47)
		var off := -(_dg(CLG_I2 + idx, idx3b) & 7)
		if move_dir & 0xA:                       # left/up: snap to the far tile edge
			off = 7 + off
		var xo := off
		var yo := off
		if move_dir & 0xC:                       # vertical move: perpendicular is x
			xo = absi(off) * new_dir
		else:
			yo = absi(off) * new_dir
		xl += xo
		yt += yo
		hspd = 0
		vspd = 0
		if (move_dir & 0x3) == 0:                # was vertical -> now crawl horizontally
			hspd = (spd_base * new_dir) & 0xFF
		else:
			vspd = (spd_base * new_dir) & 0xFF
		_dg_set(0, 0, move_dir)                  # new cling side (cling_1a:91)
		_cling_update_3a()
	elif _dg(0, 0) != 0:
		# --- Case B: cling side lost the wall -> outside corner (cling_1a:95-173) ---
		var idx2 := _bitNum(_dg(0, 0)) - 1
		idx2 += CLG_I2
		# leading corner in the travel direction (row 6 for +move, row 8 for -move)
		var idx1 := _dg(idx2, CLG_I3 + (-_bit_dir(move_dir)))
		if _dg(idx2, 0) == 0 and _dg(idx1, 0) == 0:   # centre AND leading corner off the wall
			var new_dir := _bit_dir(_dg(0, 0))
			var xo := 0
			var yo := 0
			var wx := 0                          # 1-px-past-the-corner wrap probe
			var wy := 0
			match move_dir:
				1:
					xo = -((_dg(idx1, 1) & 7) + 1)
					yo = absi(xo) * new_dir
					wx = _dg(idx1, 1) + xo
					wy = _dg(idx1, 2) + (4 * new_dir)
				2:
					xo = (7 - (_dg(idx1, 1) & 7)) + 1
					yo = absi(xo) * new_dir
					wx = _dg(idx1, 1) + xo
					wy = _dg(idx1, 2) + (4 * new_dir)
				4:
					yo = -((_dg(idx1, 2) & 7) + 1)
					xo = absi(yo) * new_dir
					wx = _dg(idx1, 1) + (4 * new_dir)
					wy = _dg(idx1, 2) + yo
				8:
					yo = (7 - (_dg(idx1, 2) & 7)) + 1
					xo = absi(yo) * new_dir
					wx = _dg(idx1, 1) + (4 * new_dir)
					wy = _dg(idx1, 2) + yo
			if collide_solid_grid(wx, wy) & TID_SOLID1:
				# wrap around the outside corner; flip cling side to the adjacent face
				xl += xo
				yt += yo
				hspd = 0
				vspd = 0
				if (move_dir & 0x3) == 0:
					hspd = (spd_base * new_dir) & 0xFF
				else:
					vspd = (spd_base * new_dir) & 0xFF
				if move_dir & 0x3:
					_dg_set(0, 0, move_dir ^ 0x3)  # horizontal move: flip RGT<->LFT pair
				else:
					_dg_set(0, 0, move_dir ^ 0xC)  # vertical move: flip BTM<->TOP pair
				_cling_update_3a()
			elif _dg(0, 4) == 0:                  # nothing solid anywhere -> DETACH
				_dg_set(0, 0, 0)
				_cling_update_4a()


## Bubble_cling_update_3a: step the skull `rotation` at a turn/wrap so "up"
## keeps pointing away from the wall as it rounds corners.
func _cling_update_3a() -> void:
	if hspd != 0 and (_clg_rotation & 1) != 0:            # horizontal orientation
		_clg_rotation += GameObj.byte_dir(hspd) * _sign_(_dg(0, 0) & 8)
		return
	if vspd != 0 and (_clg_rotation & 1) == 0:            # vertical orientation
		_clg_rotation += GameObj.byte_dir(vspd) * _sign_(_dg(0, 0) & 1)
		return


## Bubble_cling_update_4a: re-seat orientation on detach so the next re-attach
## draws correctly; clamps rotation back to 0-3.
func _cling_update_4a() -> void:
	if hspd != 0:
		_clg_rotation += (_clg_rotation & 1) * -GameObj.byte_dir(hspd)
	else:
		_clg_rotation += int(not (_clg_rotation & 1)) * -GameObj.byte_dir(vspd)
	_clg_rotation = _clg_rotation & 3


# GM bit helpers (bit1st/bitNum/byte_bit_dir/sign_) — cling-local ports.
static func _bit1st(v: int) -> int:            # 1st set bit value (bit1st.gml)
	if v <= 0:
		return 0
	var b := 1
	while b <= v:
		if (v & b) != 0:
			return b
		b <<= 1
	return 0

static func _bitNum(v: int) -> int:            # 1-based bit number of 1st set bit (bitNum.gml)
	if v <= 0:
		return 0
	var n := 1
	var a := v
	while a > 0:
		if (a & 1) != 0:
			return n
		a >>= 1
		n += 1
	return 0

static func _byte_bit_dir(h: int, vv: int) -> int:  # byte_bit_dir.gml
	var r := 0
	if h != 0:
		r |= (1 << (1 if h >= 0x80 else 0))    # $01-7F->$1, $80-FF->$2
	if vv != 0:
		r |= (4 << (1 if vv >= 0x80 else 0))   # $01-7F->$4, $80-FF->$8
	return r

static func _sign_(v: int) -> int:             # sign_.gml: -1 for anything not >0
	return 1 if v > 0 else -1


## Bubble_udp.gml:10: awake, it runs through the flash palettes all the time.
func udp_flash() -> int:
	return -1 if is_dormant else (GameObj.gcounter1 >> int(is_giant)) & 3


var udp_awake := false
var udp_flip := false
var udp_skull: Texture2D


## Bubble_udp.gml. How far the skull is turned is Bubble_draw.gml's to read.
func udp() -> void:
	udp_awake = not is_dormant
	udp_flip = facing < 0 and udp_awake
	udp_skull = _skull


## Bubble_draw.gml:5-8, 21: rotation * 90, the top of the skull away from the wall. GM turns
## against the clock, Godot with it.
func skull_angle() -> float:
	return -deg_to_rad(_clg_rotation * 90)


func _draw() -> void:
	if not udp_shown():
		return
	if is_giant and _giant_a != null and _giant_b != null:
		# 2x2 quadrants mirrored (Bubble_draw GIANT branch)
		draw_texture(_giant_a, Vector2(0, 0))
		draw_texture(_giant_b, Vector2(0, 16))
		draw_set_transform(Vector2(32, 0), 0.0, Vector2(-1, 1))
		draw_texture(_giant_a, Vector2(0, 0))
		draw_texture(_giant_b, Vector2(0, 16))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if _aura != null and udp_awake:
		draw_gm(_aura, udp_flip)                  # aura stays upright (Bubble_draw:24)
	if udp_skull != null:
		if is_cling:
			# ONLY the skull rotates, rotation*90 about the body centre (8,8)
			# (Bubble_draw:25 draw_sprite_ _ROT; spr_Skull origin 8,8).
			draw_set_transform(Vector2(8, 8), skull_angle(), Vector2.ONE)
			draw_texture(udp_skull, Vector2(-8, -8))   # (the same from both sides)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_gm(udp_skull, udp_flip)
