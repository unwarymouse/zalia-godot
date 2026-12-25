class_name SpikeTrap
extends GameObj
## GM SpikeTrapA (obj 206, SpTrA) + SpikeTrapB (obj 207, SpTrB).
##
## SLIDER (A, SpikeTrapA_init2/update/udp): a spike ball that slides on one axis
## at a fixed speed, pauses Idle_DURATION1 (64) frames at each wall, then
## reverses — wall-to-wall forever. `_Direction` bits 1=+x/2=-x/4=+y/8=-y; a
## both-bits form aims at the PC once at spawn. `_Skull` swaps to sprite 585.
## Palette PI_MOB_BLU, atk 3 (PalcF/PalcG: 6), hp 0 (SWDc = sword clank).
##
## ROLLER (B, SpikeTrapB_init2/update): a Myu-sprite ball under gravity that
## rolls along the floor, reverses at walls, and (ver 2) turns at ledges
## instead of falling off (ver 1 rolls off). Speed 1..4 << 3 (0.5..2 px/f).
##
## Both: SpikeTrap_out_of_bounds despawns 8px outside the ROOM bounds.

enum Kind { SLIDER, ROLLER }

const ROLL_GRAV := 2
const CS_ROW := 20                  # data CSn of SpTrB

var kind: int = Kind.SLIDER
var ver := 1
var ww := 16
var hh := 16
var facing := 1
var dead := false
var idle_dur := 64
var idle_timer := 64
var hspd_dir := 1
var _tex_a: Texture2D
var _tex_b: Texture2D          # roller alt frame (232/233)


# --- SLIDER (SpikeTrapA) --------------------------------------------------
static func make_slider(s: Dictionary, pc_cx: int, pc_cy: int, sx: int, sy: int) -> SpikeTrap:
	var t := SpikeTrap.new()
	t.kind = Kind.SLIDER
	t.ver = 1
	# sprite: 575, or 585 when _Skull is in the raw extras
	var skull := false
	for e in s.get("extras", []):
		if str(e).find("_Skull") >= 0:
			skull = true
	t._tex_a = load("res://assets/enemies/spr_%s_0.png" % ("SpikeBall09" if skull else "Spike_ball_2a"))
	# palette: per-spawn _PI wins, else PI_MOB_BLU
	t._data("SpTrA", 1, str(s.get("pal", "")))
	# Idle_DURATION1 (0 -> 1), _Direction (default 4, aim-at-PC both-bit forms)
	t.idle_dur = maxi(1, int(s.get("duration", 64)))
	t.idle_timer = t.idle_dur
	var dir := clampi(int(s.get("dir", 4)), 1, 12)
	var tcx := sx + (t.ww >> 1)
	var tcy := sy + (t.hh >> 1)
	if (dir & 3) == 3 or (dir & 12) == 12:
		if dir & 3:
			dir = 1 << (1 if tcx > pc_cx else 0)     # aim toward the PC (x)
		else:
			dir = 4 << (1 if tcy > pc_cy else 0)      # aim toward the PC (y)
	var spd := clampi(int(s.get("speed", 32)), 1, 127)
	var signed := spd if (dir & 5) > 0 else ((256 - spd) & 255)   # sign_(dir&5): 0 -> -1
	if dir & 3:
		t.hspd = signed
		t.vspd = 0
	else:
		t.hspd = 0
		t.vspd = signed
	# Base tier from the data grid: combat.json SpTrA 01 atk_lvl = _ATK1 = 3
	# (GameObjectData_Create data_go_prop2 line 416; _ATK1 set line 410 --
	# extractor-v2 recovered the row). SpikeTrapA_init2.gml:72-74 overrides to
	# $06 in PalcF/PalcG at RUNTIME (an area switch, not data) -- stays in code.
	if GameObj.area_prefix in ["PalcF", "PalcG"]:
		t.attack_level = 6
	return t


# --- ROLLER (SpikeTrapB) --------------------------------------------------
static func make_roller(s: Dictionary) -> SpikeTrap:
	var t := SpikeTrap.new()
	t.kind = Kind.ROLLER
	t.ver = int(s.get("ver", 2))
	t.oneway_uses_vsub = true
	t._tex_a = load("res://assets/enemies/spr_Myu_2a_0.png")
	t._tex_b = load("res://assets/enemies/spr_Myu_2b_0.png")
	t._data("SpTrB", t.ver, str(s.get("pal", "")))
	t.hspd_dir = -1 if int(s.get("dir", 1)) < 0 else 1
	var spd := clampi(int(s.get("speed", 2)), 1, 4) << 3       # 8..32 (0.5..2 px/f)
	t.hspd = (spd * t.hspd_dir) & 255
	t.vspd_grav = ROLL_GRAV
	t.vspd = 0
	t.ogr = 2
	return t


## The data row (GameObjectData_Create.gml:416, :421-422); the spawn row may name a colour.
func _data(nm: String, v: int, pal: String) -> void:
	if pal in ["ORG", "RED", "BLU", "PUR"]:
		pal_override = pal
	set_combat(nm, v)
	set_vitals(StatTables.DL_HP_DEFAULT[0], 0)
	death_body_size = Vector2i(16, 16)
	z_index = 48


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


## SpikeTrapA_update / SpikeTrapB_update.gml. The sword only clanks (react_sword 0xFF00);
## with the sword upgrade it destroys the trap (GOB_body_collide_pc_sword.gml:32-36).
func tick(player: Player) -> void:
	if not go_begin():
		return
	if kind == Kind.SLIDER:
		_tick_slider()
	else:
		_tick_roller()
	if not gob_2(player):
		collide_pc(player)
		if _out_of_bounds():
			dead = true
			queue_free()
			return
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_slider() -> void:
	if idle_timer > 0:
		idle_timer -= 1
	if idle_timer == 0:
		if hspd != 0:
			step_x_44()
		if vspd != 0:
			step_y_44()
	go_cs()
	if cs & 15:
		# x and y are the centre, 8 px in: the same 8 px grid
		if cs & 1:
			xl = (xl >> 3) << 3
		if cs & 2 and xl & 7:
			xl = ((xl >> 3) << 3) + 8
		if cs & 8 and yt & 7:
			yt = ((yt >> 3) << 3) + 8
		if cs & 4:
			yt = (yt >> 3) << 3
		go_cs()
		hspd = (256 - hspd) & 255
		vspd = (256 - vspd) & 255
		idle_timer = idle_dur


## CS_OFF row 20 is the ball, row 21 the same with its side sensors 8 px lower, in the
## floor: no floor there = a ledge.
func _tick_roller() -> void:
	step_x_44()
	go_update_y(vspd_grav)
	set_cs_row(CS_ROW + 1)
	go_cs()
	var ahead := cs
	set_cs_row(CS_ROW)
	go_cs()
	if cs & 4:
		solid_clip_correction(0)
		vspd = 0
	if cs & 3 or (not (ahead & 3) and ver == 2):
		var right := (cs & 2) != 0 if cs & 3 else hspd_dir < 0      # it goes back right
		var x := (((xl + 8) >> 3) + (1 if right else 0)) << 3
		xl = x + (cs_lft[0].x + 1) * (-1 if right else 1) - 8
		go_cs()
		hspd = (256 - hspd) & 255
		hspd_dir = byte_dir(hspd)


## SpikeTrap_out_of_bounds.gml: 8 px outside the camera's part of the room.
func _out_of_bounds() -> bool:
	var cx := xl + (ww >> 1)
	var cy := yt + (hh >> 1)
	return cx <= GmView.cam_xl_min() - 8 or cx >= GmView.cam_xr_max() + 8 \
		or cy <= GmView.cam_yt_min() - 8 or cy >= GmView.cam_yb_max() + 8


func _draw() -> void:
	if dstate != DState.NORMAL and not death_body_visible():
		return
	var t := _tex_a
	if kind == Kind.ROLLER and GameObj.gcounter1 & 16:      # GOB_udp_1(16)
		t = _tex_b
	if t != null:
		draw_gm(t, facing < 0)
