class_name Elevator
extends Node2D
## Elevator (obj 196): a 24x48 cage that carries Link up and down a shaft. All 34 lifts of
## the game are the A kind (ElevA). Elevator_update looks for Link in the object pump; the
## ride itself, Elevator_update_1, is a part of Link's own step (PC_update_vertical.gml:1-9),
## so a lift stands still whenever Link's step does not run.

const WW := 24                # spr_Placement_24x48
const HH := 48
const VSPD := 24              # ElevatorA_init_1.gml:13-16, 4.4
const BODY_HB := 18           # combat.json ElevA: the band Link's feet stand in
const PLATE_OFF := 20         # BODY_SPR_YOFF
const CHAIN_CNT := 5
const CHAIN_MASK := 15        # (4 << CHAIN_TIMING) - 1

var xl := 0
var yt := 0
var spawn_xl := 0             # where PC_spawn puts it back to, with Link on it
var spawn_yt := 0
var cx: int:                  # GM x
	get: return xl + (WW >> 1)
var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0
## _ExitData: the 2-hex numbers of the exits it leads to. "" = _ExitData 0, a lift for show.
var exit_data := ""
## A bare data_spawn(196) row has no _ExitData at all: a lift inside one room, which waits at
## another height for each exit he can come from (Elevator_init2.gml:80-103).
var bare := false
var exit_rows := {}           # exit number -> row
var silent := false           # _MazIs_F8

var _ysub := 0
var _chain := 0               # chain_yoff_1
var _chain2 := 0              # chain_yoff_2: 0 as well until it first moves (ElevatorA_init_1.gml:9-10)


static var _tex := {}


static func make(elx: int, ely: int, ex_data: String) -> Elevator:
	var m := Elevator.new()
	m.exit_data = ex_data
	m.place_px(elx, ely)
	if _tex.is_empty():
		_tex["body"] = load("res://assets/enemies/spr_Elevator_2a_WRB_0.png")
		_tex["chain"] = load("res://assets/enemies/spr_Elevator_chain_2a_WRB_0.png")
		_tex["gear"] = load("res://assets/enemies/spr_Elevator_gear_1a_WRB_0.png")
	m.z_index = 18
	# Elevator_draw pal_swap_set(palidx), PI_MOB_ORG (GameObjectData_Create:165,1029)
	m.material = Palette.mob_material("ORG", true)
	return m


## (px, py) = the row's x, y: the middle and the top of the cage (Elevator_init2.gml:4-6).
func place_px(px: int, py: int) -> void:
	spawn_xl = px - (WW >> 1)
	spawn_yt = py
	to_spawn()


func to_spawn() -> void:
	xl = spawn_xl
	yt = spawn_yt
	position = Vector2(xl, yt)


## Where his feet stand.
func floor_y() -> int:
	return yt + HH - 8


func serves(num: int) -> bool:
	for i in exit_data.length() >> 1:
		if exit_data.substr(i * 2, 2).hex_to_int() == num:
			return true
	return false


## Elevator_init2.gml:8-103. `exit` = the exit he comes in by, `pc_y` his centre.
func init2(exit: Dictionary, pc_y: int) -> void:
	var num := int(exit.get("num", -1))
	if bare:
		if exit_rows.has(num):
			spawn_yt = int(exit_rows[num]) << 3
			to_spawn()
		return
	if exit_data == "":
		_show_piece(pc_y)
		return
	if not serves(num):
		return
	match (num >> 4) & 15:                     # it waits outside, 16 px past the edge
		1:
			spawn_xl = GmView.cam_xr_max() + 16 - WW
		2:
			spawn_xl = GmView.cam_xl_min() - 16
		4:
			spawn_yt = GmView.cam_yb_max() + 16 - HH
		8:
			spawn_yt = GmView.cam_yt_min() - 16
	to_spawn()


## :15-30. Link above it: find_row_solid is handed the x in pixels as a column and one single
## try, so as good as nothing happens. Link below it: it stands on the ground under it.
func _show_piece(pc_y: int) -> void:
	if solid.is_empty() or solid_w <= 0:
		return
	if pc_y < yt + (HH >> 1):
		var clm := (cx >> 3) << 3
		var row := (yt + (HH >> 1)) >> 3
		if clm < solid_w and row >= 0 and row < solid_h and solid[row * solid_w + clm] & 1:
			spawn_yt = row << 3
		else:
			spawn_yt = (yt >> 3) << 3
	else:
		spawn_yt = GameObj.get_ground_y(solid, solid_w, solid_h, cx, yt + HH, 1, yt) - HH
	to_spawn()


func body_rect() -> Rect2:
	var r: Array = CombatData.body_hb(BODY_HB)
	return Rect2(xl + int(r[0]), yt + int(r[1]), int(r[2]), int(r[3]))


## Elevator_update.gml.
func tick(player) -> void:
	if player != null and body_rect().intersects(player.body_box()):
		player.elevator = self
	position = Vector2(xl, yt)
	queue_redraw()


## Elevator_update_1.gml.
func ride(pc: Player) -> void:
	pc.ogr = 0
	pc.vspd = 0
	var rqst := pc._in_v                       # Input.vHeld: Down 4, Up 8
	if pc.entry_walk > 0:
		if pc.entry_side & 3:
			rqst = (pc.entry_side & 3) ^ 3
		if pc.entry_side & 12:
			rqst = (pc.entry_side & 12) ^ 12
	var stop := pc.cs & 15
	for i in WW >> 3:
		var c := (xl + 4 + (i << 3)) >> 3
		var r := (yt + 8) >> 3
		if c >= 0 and r >= 0 and c < solid_w and r < solid_h \
				and (solid[r * solid_w + c] & 255) == 1:
			stop |= 8
			break
	var move := rqst & ~stop
	var hs := (VSPD * GameObj.bit_dir(move & 3)) & 255
	var vs := (VSPD * GameObj.bit_dir((move >> 2) & 3)) & 255
	var x0 := xl
	var y0 := yt
	if hs != 0 or vs != 0:
		if hs != 0:
			xl += (VSPD >> 4) * GameObj.byte_dir(hs)
		if vs != 0:
			var st := FixedMath.step_44(vs, _ysub)
			_ysub = st[1]
			yt += st[0]
		if not silent:
			GameAudio.keepalive("_ElevatorMove", self)
	var ok := hs != 0 or vs != 0 or rqst == 0   # _C1
	if ok:
		var diff := floor_y() - (pc.yt + pc.hh())
		var d := signi(diff)
		if diff != 0:
			pc.y_change = diff
		if d != 0 and (xl != x0 or yt != y0):
			_chain = (_chain - d) & CHAIN_MASK
			_chain2 = _chain ^ CHAIN_MASK
	pc.yt = floor_y() - pc.hh()
	pc.position = Vector2(pc.xl, pc.yt)
	if pc.entry_walk > 0 and _is_in(pc, ok, stop):
		pc.entry_walk = 0
	position = Vector2(xl, yt)


## :101-147: he is in the room once the cage is 8 px inside the edge, or can't go on.
func _is_in(pc: Player, ok: bool, stop: int) -> bool:
	match pc.entry_side:
		1:
			return xl + WW <= GmView.cam_xr_max() - 8 if ok else stop & 2 != 0
		2:
			return xl >= GmView.cam_xl_min() + 8 if ok else stop & 1 != 0
		4:
			return yt + HH <= GmView.cam_yb_max() - 8 if ok else stop & 8 != 0
		8:
			return yt >= GmView.cam_yt_min() + 8 if ok else stop & 4 != 0
	return false


## Elevator_draw.gml, Elevator_udp.gml: the right-hand chain and gears are mirrored, and the
## gears turn over every 16 px.
func _draw() -> void:
	var chain: Texture2D = _tex.get("chain")
	var gear: Texture2D = _tex.get("gear")
	var body: Texture2D = _tex.get("body")
	var y1 := 8 + (_chain >> 2)
	var y2 := 8 + (_chain2 >> 2)
	for i in CHAIN_CNT:
		_part(chain, 4, y1 + (i << 3), 1, 1)
		_part(chain, WW - 4, y2 + (i << 3), -1, 1)
	var ys := 1 if yt & 16 else -1
	var top := (HH >> 1) - PLATE_OFF
	var btm := (HH >> 1) + PLATE_OFF
	_part(gear, 4, top, 1, ys)
	_part(gear, WW - 4, top, -1, ys)
	_part(gear, 4, btm, 1, -ys)
	_part(gear, WW - 4, btm, -1, -ys)
	_part(body, WW >> 1, top, 1, 1)
	_part(body, WW >> 1, btm, 1, -1)
	draw_set_transform(Vector2.ZERO)


func _part(tex: Texture2D, x: int, y: int, sx: int, sy: int) -> void:
	if tex == null:
		return
	draw_set_transform(Vector2(x, y), 0.0, Vector2(sx, sy))
	draw_texture(tex, -(tex.get_size() / 2.0).floor())
