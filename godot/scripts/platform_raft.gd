class_name PlatformRaft
extends GameObj
## GM PlatformRaft (obj 257, PlatformRaft_init_1/init_2/update/udp/draw): the sea
## raft that ferries the PC across open water in the East_A "Riding RAFT" scenes
## (EastA_100..103 = rooms $74..$77). A one-way SOLID plank (TID_ONEWY1) the PC
## stands on; it slides horizontally at hspd1 $0C (12/16 = 0.75 px/f) and carries
## any rider along with it (update_go_xy_on_moving_platform).
##
## Dock state machine (PlatformRaft_init_1): DOCKED0 waits for the PC to board,
## FREE0 crosses freely, FREE1 crosses toward a dock (-> DOCKED1 on arrival),
## DOCKED1 waits for the PC to step off. Launch scenes ($74/$77, path "_Dock")
## start DOCKED; the mid-sea scenes ($75/$76) start FREE0 and snap under the PC
## (PlatformRaft_init_2 ver-1 `set_xy(id, pc.x, y)`).
##
## A solid object of type 2 (GameObj.solid_insts): solid from above only, one frame's move behind
## its picture. Whoever stands on it is carried by its step, sideways and with the swell.
##
## GM gate (PlatformRaft_init_2:1): the raft only spawns when f.items & ITM_RAFT
## (bit 2 = 4). The ferry rooms are unreachable without the raft, so the gate is
## effectively always true; left to the Main dispatch (see the returned snippet).
##
## Cosmetics (Batch 4):
##  - WaterUndulate y-bob (PlatformRaft_update:57-82 + init_2:65-72): every
##    WaterUndulate_dur frames the deck moves 1px along WaterUndulate_dir and the
##    room's animated-liquid tile layer is shifted the same 1px
##    (tile_layer_shift(dg_anim_liquid[0,0], 0, dir), update:63). yoff walks
##    -2..+2 (dir flips at |yoff|==2); dwell = DUR1 48 at the extremes, DUR2 20
##    at +-1, DUR3 12 at 0 (init_2:65-67). The move is the
##    raft's own (set_xy), so its riders go up and down with it.
##  - DistantWater parallax: DEAD CODE in the shipped game — PlatformRaft_init_2
##    :75 computes DistantWater_undulate and :76 immediately zeroes it, so the
##    update:83-96 block never runs. Not ported, on purpose.

const HSPD1 := 12                # init_2 ver-1: hspd1 = $0C -> 0.75 px/f
const RAFT_TS_X := 0             # ts_Man_made_1a_WRB TSRC $A0 -> tile (0, 10)
const RAFT_TS_Y := 80
const ITM_RAFT := 4              # f.items bit 2

# WaterUndulate (PlatformRaft_init_2:65-72, ver 1)
const WU_DUR1 := 48              # init_2:65 — dwell at |yoff| 2
const WU_DUR2 := 20              # init_2:66 — dwell at |yoff| 1
const WU_DUR3 := 12              # init_2:67 — dwell at |yoff| 0
const WU_YOFF_MAX := 2           # init_2:70

enum Dock { DOCKED0, DOCKED1, FREE0, FREE1 }   # init_1 dock_state enum order

var ww := 64                     # spr_Placement_64x08 default width
var hh := 8
var hspd_dir := 1
var dock_state: int = Dock.FREE0
var dock_xc := 0                 # dock centre x (px) — set when path == "_Dock"
var path := ""
var _inited := false

# WaterUndulate state (PlatformRaft_init_2:68-72)
var wu_dur := WU_DUR1            # init_2:68  WaterUndulate_dur = DUR1
var wu_timer := WU_DUR1          # init_2:69  timer = dur
var wu_yoff := WU_YOFF_MAX       # init_2:71  yoff = yoff_MAX (+2)
var wu_dir := -1                 # init_2:72  dir = -sign_(yoff) = -1

var _tile_tex: Texture2D
var bgr_material: Material = null


static func make(s: Dictionary) -> PlatformRaft:
	var r := PlatformRaft.new()
	r.ww = int(s.get("width", 64))
	if r.ww <= 0:
		r.ww = 64
	r.hspd_dir = 1 if int(s.get("dir", 1)) >= 0 else -1
	r.path = str(s.get("path", ""))
	# PlatformRaft_init_2.gml:8 GO_depth_init(-34): one slot IN FRONT of the
	# PC (PC_init.gml:11 depth -33)
	r.z_index = RenderLayers.RAFT
	r._tile_tex = load("res://assets/tilesets/ts_Man_made_1a_WRB.png")
	return r


func _ready() -> void:
	if bgr_material != null:
		material = bgr_material
	add_to_group("rafts")        # Spawner_Bago/Moby raft-crossing lookup


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	dock_state = Dock.DOCKED0 if path == "_Dock" else Dock.FREE0
	dock_xc = xl + (ww >> 1) if path == "_Dock" else 0
	# init_2:49-50 + ver-1 :63-64: hspd is set AT CREATION (docked rafts too) —
	# Spawner_Bago/Moby gate their raft-crossing branch on PlatformRaft.hspd.
	hspd = (HSPD1 * hspd_dir) & 255
	position = Vector2(xl, yt)
	add_to_solid_insts(2)                    # Platform_init_1; its box comes with the first step


## PlatformRaft_init_2.gml:41-64, what depends on the side Link comes in by.
func _enter(player: Player) -> void:
	var side := player.entry_side & 3
	if path == "_Dock" and (side == 0 or side == (1 if hspd_dir > 0 else 2)):
		dock_state = Dock.FREE1              # he comes in on the raft
	if dock_state != Dock.DOCKED0:
		xl = player.xl + (Player.WW >> 1) - (ww >> 1)
	if side != 0:
		hspd_dir = -1 if side & 1 else 1
	hspd = (HSPD1 * hspd_dir) & 255


## WaterUndulate (PlatformRaft_update:57-82): the raft and the water's tiles, 1 px at a time.
func _tick_swell() -> void:
	if wu_timer == 0:
		return
	wu_timer -= 1
	if wu_timer > 0:
		return
	yt += wu_dir
	_shift_water_layer(wu_dir)
	wu_yoff += wu_dir
	if absi(wu_yoff) == WU_YOFF_MAX:
		wu_dir = -wu_dir
	wu_dur = [WU_DUR3, WU_DUR2, WU_DUR1][absi(wu_yoff)]
	wu_timer = wu_dur
	# DistantWater block (update:83-96): dead in GM — init_2:76 zeroes
	# DistantWater_undulate. Intentionally not ported.


## tile_layer_shift on the room's first moving liquid (update:63)
func _shift_water_layer(dy: int) -> void:
	var tw = get_parent().get_node_or_null("TileWorld") if get_parent() != null else null
	if tw != null and not tw.liquids.is_empty():
		tw.liquids[0][0].position.y += dy


## PlatformRaft_update
func tick(player: Player) -> void:
	if player != null and not _inited:
		_inited = true
		_enter(player)
	var x_prev := xl
	var y_prev := yt
	var aboard := player != null and player.btm_inst == self
	if dock_state == Dock.FREE0 or dock_state == Dock.FREE1:
		if hspd != 0:
			step_x_44()
		var to_dock := signi(xl + (ww >> 1) - dock_xc)
		if dock_state == Dock.FREE1 and (to_dock == 0 or to_dock == hspd_dir):
			dock_state = Dock.DOCKED1
			_turn()
		# empty and out of the room: it comes back
		var room_w := solid_w << 3
		if not aboard and not (xl < room_w + ww and xl + ww > -ww):
			_turn()
			if dock_xc != 0 and -signi(xl + (ww >> 1) - dock_xc) == hspd_dir:
				dock_state = Dock.FREE1
	elif player != null and player.stun_timer == 0 and player.ogr == 0:
		if dock_state == Dock.DOCKED0:
			if aboard and absi(player.xl + (Player.WW >> 1) - (xl + (ww >> 1))) <= 16:
				dock_state = Dock.FREE0
		elif not aboard:
			dock_state = Dock.DOCKED0
	_tick_swell()
	carry_riders(xl - x_prev, yt - y_prev, player)
	solid_box = Rect2i(xl, yt, ww, hh)
	position = Vector2(xl, yt)
	queue_redraw()


func _turn() -> void:
	hspd_dir = -hspd_dir
	hspd = (HSPD1 * hspd_dir) & 255


func _draw() -> void:
	if _tile_tex != null:
		var n := ww >> 3
		for i in n:
			draw_texture_rect_region(_tile_tex, Rect2(i * 8, 0, 8, 8),
				Rect2(RAFT_TS_X, RAFT_TS_Y, 8, 8))
	else:
		draw_rect(Rect2(0, 0, ww, hh), Color(0.55, 0.35, 0.16))
