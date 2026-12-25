class_name EnemyBumper
extends GameObj
## Blooby (obj 223, parent GOB2) — a bouncing pogo BUMPER, not an enemy:
## no HP pipeline, no touch damage, no sword damage (Blooby_update has no
## enemy_collide_pc_body / GOB_update_2 calls). Sources (SPAWN_EXTRAS_PLAN
## §1.5, all read 2026-07-05): Blooby_init1/init2/update/udp.
##  - Moves 4.4 on both axes inside the [XC_MIN..XC_MAX]×[YC_MIN..YC_MAX]
##    patrol box; the bound edges inject cs bits and it reflects only while
##    moving TOWARD the hit side (Blooby_update:8-31).
##  - Re-faces the PC every 64 frames while hspd == 0.
##  - Sword reactions (IDLE only): falling DOWNSTAB → Link bounces up at
##    -max(1.3, |pc_vspd|·1.4) (ver 2: fixed -6 and the sword's centre 8px
##    band must overlap); STAND/CROUCH stab → pushback 48 + control lock;
##    UPSTAB → nothing. Reaction = 47f anim + _ElevatorMove + _Stab.
##  - ver 2 then runs the blink cooldown chain 12 → 128 → 16 frames
##    (sub_state COOLDOWN0..2; stabs do nothing while it cools).
## Spawn args: _Data1..8 positional (hdir, hspd, vdir, vspd, XC/YC bounds).
## The 5 MazIs_254 spawns use the NAMED string form GM's positional read
## chokes on (§1.4) — port takes the dev intent: parse them by name.
## User eyeball pending: if GM's Maze-Island Bloobys are visibly STATIONARY,
## flip DEV_INTENT_NAMED_ARGS to false.

const DEV_INTENT_NAMED_ARGS := true

enum Sub { IDLE, CD0, CD1, CD2 }

const PUSHBACK := 48            # hspd_PUSHBACK (pushback_pc arg)
const BOUNCE_BASE := 1.4        # BounceVelocity_BASE
const REACT_DUR := 47           # ((ReactionAnim_TIMING*3)<<1)-1
const CD_TIMES := [0, 12, 128, 16]

var ver := 1
var ww := 16
var hh := 16
var facing := -1
var sub_state: int = Sub.IDLE
var timer := 0
var patrol_hdir := 1            # hspd_dir (patrol axis sign; NOT the draw flip)
var patrol_vdir := -1
var xc_min := 8
var xc_max := 0
var yc_min := 8
var yc_max := 0
var react_timer := 0            # ReactionAnim_timer

static var _tex: Array = []     # [1a walk, 1b walk, 2a reaction]


static func make(version: int, s: Dictionary, room_w: int, room_h: int) -> EnemyBumper:
	var m := EnemyBumper.new()
	m.ver = version
	m.cs_top = [Vector2i(5, 0), Vector2i(11, 0)]
	m.cs_btm = [Vector2i(5, 16), Vector2i(11, 16)]
	m.cs_rgt = [Vector2i(13, 4), Vector2i(13, 12)]
	m.cs_lft = [Vector2i(3, 4), Vector2i(3, 12)]
	m.oneway_uses_vsub = true
	m.set_vitals(255, 0)                       # hp_idx 31 = 255: effectively unkillable
	# init2 ver palettes; pal_override so set_combat's data pal (PUR both vers)
	# can't clobber the ver-2 RED (GM init2 runs AFTER the data palette)
	m.pal_override = "RED" if version == 2 else "PUR"
	m.apply_mob_palette(m.pal_override)
	m.xc_max = room_w - 8                      # init1 defaults: cam clamp ± half dims
	m.yc_max = room_h - 8
	m._read_spawn_args(s)
	if _tex.is_empty():
		_tex = [load("res://assets/enemies/spr_Blooby_1a_1_0.png"),
			load("res://assets/enemies/spr_Blooby_1b_1_0.png"),
			load("res://assets/enemies/spr_Blooby_2a_2_0.png")]
	return m


## GM str_hex over an extras tail: uppercase hex only, junk chars shift in 0.
static func _hex(t: String) -> int:
	var s := t
	if s.length() > 8:
		s = s.substr(s.length() - 8)
	var r := 0
	for i in s.length():
		r = (r << 4) | maxi(0, "0123456789ABCDEF".find(s[i]))
	return r


## Blooby_init2 over the extracted _Data slots (spawns.json "extras").
func _read_spawn_args(s: Dictionary) -> void:
	var ex: Array = s.get("extras", [])
	var hs := 0
	var vs := 0
	var any_str := false
	for v in ex:
		if v is String:
			any_str = true
			break
	if any_str and DEV_INTENT_NAMED_ARGS:
		# MazIs named form: parse by prefix (the _Direction variants FIRST --
		# "_HSPD" is a prefix of "_HSPD_Direction")
		for v in ex:
			if not (v is String):
				continue
			var t: String = v
			if t.begins_with("_HSPD_Direction"):
				patrol_hdir = -1 if "-" in t else 1
			elif t.begins_with("_VSPD_Direction"):
				patrol_vdir = -1 if "-" in t else 1
			elif t.begins_with("_HSPD"):
				hs = _hex(t.substr(5))
			elif t.begins_with("_VSPD"):
				vs = _hex(t.substr(5))
			elif t.begins_with("_XC_MIN"):
				xc_min = _hex(t.substr(7))
			elif t.begins_with("_XC_MAX"):
				xc_max = _hex(t.substr(7))
			elif t.begins_with("_YC_MIN"):
				yc_min = _hex(t.substr(7))
			elif t.begins_with("_YC_MAX"):
				yc_max = _hex(t.substr(7))
	elif not any_str:
		# plain positional numbers (the common ", 1, 0" form): GM slot order
		if ex.size() >= 1:
			patrol_hdir = 1 if float(ex[0]) > 0 else -1   # sign_
		if ex.size() >= 2:
			hs = int(ex[1])
		if ex.size() >= 3:
			patrol_vdir = 1 if float(ex[2]) > 0 else -1
		if ex.size() >= 4:
			vs = int(ex[3])
		if ex.size() >= 5:
			xc_min = int(ex[4])
		if ex.size() >= 6:
			xc_max = int(ex[5])
		if ex.size() >= 7:
			yc_min = int(ex[6])
		if ex.size() >= 8:
			yc_max = int(ex[7])
	hspd = (clampi(hs, 0, 32) * patrol_hdir) & 255
	vspd = (clampi(vs, 0, 32) * patrol_vdir) & 255
	facing = patrol_hdir


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func tick(player: Player) -> void:
	can_draw = false
	if react_timer > 0:
		react_timer -= 1
	if timer > 0:
		timer -= 1
	step_x_44()
	step_y_44()
	update_cs_base(patrol_hdir)
	# patrol-box edges inject cs bits (Blooby_update:8-19; sensor pts are world px)
	if hspd != 0:
		if xl + 13 >= xc_max + 8:
			cs |= 1
		if xl + 3 < xc_min - 8:
			cs |= 2
	if vspd != 0:
		if yt + 16 >= yc_max + 8:
			cs |= 4
		if yt < yc_min - 8:
			cs |= 8
	# reflect only while moving toward the hit side (sign_(cs&1): 0 -> -1)
	if (cs & 3) and hspd != 0 and patrol_hdir == (1 if (cs & 1) else -1):
		patrol_hdir = -patrol_hdir
		hspd = (FixedMath.abs8b(hspd) * patrol_hdir) & 255
		facing = patrol_hdir
	if (cs & 12) and vspd != 0 and patrol_vdir == (1 if (cs & 4) else -1):
		patrol_vdir = -patrol_vdir
		vspd = (FixedMath.abs8b(vspd) * patrol_vdir) & 255
	if hspd == 0 and (GameObj.gcounter1 & 63) == 0 and player != null:
		facing = 1 if player.xl > xl else -1
	vitals_tick()
	# sword contact = GM cs|=32
	var sword_hit := false
	if player != null and not player.dead_flag:
		var sw: Rect2 = player.sword_box()
		sword_hit = sw.size.x > 0 and body_box().intersects(sw)
	match sub_state:
		Sub.IDLE:
			if timer == 0 and sword_hit:
				_react(player)
		Sub.CD0:
			if timer == 0:
				timer = CD_TIMES[2]
				sub_state = Sub.CD1
		Sub.CD1:
			if timer == 0:
				timer = CD_TIMES[3]
				sub_state = Sub.CD2
		Sub.CD2:
			if timer == 0:
				sub_state = Sub.IDLE
	position = Vector2(xl, yt)
	queue_redraw()


func _react(player: Player) -> void:
	var reacted := false
	var pv: int = player.vspd
	if player.behavior == Player.Behavior.STAB_DOWN:
		if pv != 0 and pv < 128:                     # falling downstab
			var ok := true
			if ver == 2:
				# the sword's CENTRE 8px band must overlap (or the box is
				# already narrower than 8) -- Blooby_update ver-2 gate
				var sw: Rect2 = player.sword_box()
				ok = sw.size.x < 8.0 or Rect2(
					sw.position.x + sw.size.x * 0.5 - 4.0, sw.position.y,
					8.0, sw.size.y).intersects(body_box())
			if ok:
				if ver == 2:
					player.vspd = 250                # fixed -6
				else:
					# -max(1.3, round(|vspd|*1.4)) & 255 (GM & truncates 1.3 -> 1)
					var bv := int(round(FixedMath.abs8b(pv) * BOUNCE_BASE))
					if player.is_cucco:              # :78-81
						bv += 3
					bv = maxi(1, bv)
					player.vspd = (-bv) & 255
				reacted = true
	elif player.behavior == Player.Behavior.STAB_UP:
		pass                                          # upstab: no reaction
	elif player.behavior == Player.Behavior.STAB_STAND \
			or player.behavior == Player.Behavior.STAB_CROUCH:
		player.control1_timer = 24                    # Pushback_DURATION
		player.pushback(xl + 8, PUSHBACK)             # pushback_pc(x, 48)
		reacted = true
	if reacted:
		react_timer = REACT_DUR
		GameAudio.play("_ElevatorMove", self)
		GameAudio.play("_Stab", self)
		# third layer: raw Audio.SND_STEP_1A (Blooby_update.gml:159; the sound =
		# snd_Z1_Step_1a, Audio_Create.gml:586, default vol)
		GameAudio.play_file("snd_Z1_Step_1a.wav", 1.0, self)
		if ver == 2:
			timer = CD_TIMES[1]
			sub_state = Sub.CD0


var _own_mat: Material = null
var udp_tex: Texture2D
var udp_flip := false
var udp_grey := false


## Blooby_udp.gml: in its cooldown it blinks and turns grey (PI_GUI2, p_init.gml:748)
func udp() -> void:
	udp_flip = facing < 0
	if react_timer & 8:
		udp_tex = _tex[2]                            # reaction squish frame
	elif GameObj.gcounter1 & 8:
		udp_tex = _tex[0]
	else:
		udp_tex = _tex[1]
	var cool := sub_state != Sub.IDLE
	if cool:
		can_draw = (GameObj.gcounter1 & 1) != 0
	udp_grey = cool and (sub_state == Sub.CD1 or (GameObj.gcounter1 & 2) == 0)


func _draw() -> void:
	if not udp_shown():
		return
	if _own_mat == null:
		_own_mat = material
	material = Palette.wrbg_material([Color8(188, 188, 188), Color8(62, 62, 62), Color8(1, 1, 1),
		Color.GREEN]) if udp_grey else _own_mat
	draw_gm(udp_tex, udp_flip)
