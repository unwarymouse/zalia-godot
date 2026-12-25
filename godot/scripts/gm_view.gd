class_name GmView
## The GM view — view_xview/yview/wview/hview[0] — as GAMEPLAY sees it: the
## CLAMPED camera rect for the current tick (PORT_CONTRACT §4). Static state +
## pure helpers, no Node. main.gd drives it at GM's update_view_1 points
## (g_Step_A2.gml:28 after PC_update_1, and :43-46 again only when the pump
## moved the PC); every on-screen test reads it here instead of cam.position.
##
## The Camera2D that RENDERS side-scroll rooms is centred on this view every
## frame (main._sync_drawn_view, D-6), so what is drawn is what gameplay reads
## (256-tall rooms: yt = -22, the room's bottom 8 px hidden).
##
## Sources: g_Create.gml:141-204 (VIEW_W/H, pads, use_smooth_cam_*),
## g_Room_Start.gml:315-342 (room size, view_y_page_min/max) and :758-782
## (rm_set_cam_1a + the _View_Data locks), cam_*.gml, viewXL..viewH_.gml,
## set_camera_xy.gml, update_view_1.gml + update_view_1a.gml,
## GO_update_ocs.gml, ocsH*/ocsV*/ocsHV*.gml, rectInView.gml/rectInRect.gml.

const VIEW_W := 480        # g_Create.gml:141 (rmA_Action_Wide view)
const VIEW_H := 270        # g_Create.gml:142
const VIEW_PAD_YT := 8     # g_Create.gml:187
const VIEW_PAD_YB := 8     # g_Create.gml:189-190 (VIEW_PAD_YB_OFF = 0)
const USE_SMOOTH_CAM_X := false   # g_Create.gml:201 use_smooth_cam_x = 0
const USE_SMOOTH_CAM_Y := true    # g_Create.gml:202 use_smooth_cam_y = 1
const EDGE_PAD_X := 2      # update_view_1.gml:21 _pad = 2 (x), :155 _pad = 0 (y)

## view_xview[0] / view_yview[0] / view_wview[0] / view_hview[0]
static var xl := 0
static var yt := 0
static var w := VIEW_W
static var h := VIEW_H

## g room state (g_Room_Start.gml:315-342, :758-782)
static var rm_w := 256
static var rm_h := 256
static var rm_pages_y := 1
static var view_y_page_min := 0
static var view_y_page_max := 0
static var view_lock_rm := 0
## the scene's clamped _View_Data (g_Room_Start.gml:769 clamp(val, 0, 3))
static var _view_data := 0
## g.view_lock — view_lock_rm | view_lock_boss (Boss_update_start.gml:10-11);
## main sets the boss/cutscene bits each tick from its pin state.
static var view_lock := 0
static var view_at_rm_edge := 0
static var view_dir_x := 1
static var view_dir_y := 1

## PC bookkeeping update_view_1 reads: x/y_change (displacement since the last
## update_view_1, which zeroes them at :283-284), x/y_change_dir (set_xy.gml:3-10:
## sign of the last move, persists; init_vars_phys_1a.gml:9/:21 = 0) and
## view_xl_dist/view_yt_dist (GO_update_cam_vars.gml:3-4, refreshed by
## PC_update_2a from PC_update_2 at the end of A2).
static var pc_x_change_dir := 0
static var pc_y_change_dir := 0
static var pc_view_xl_dist := 0
static var pc_view_yt_dist := 0
static var _last_pc_x := 0
static var _last_pc_y := 0
## true after room_start until the PC is placed (the first update snaps)
static var needs_snap := true

## ViewCatchUp, VER 2 (g_Create.gml:203 ViewCatchUp_VER = 2): the post-boss
## ease of the view centre onto the PC. Armed by catchup_init (ViewCatchUp_init
## .gml case 2), stepped inside update() (update_view_1.gml:58-67 / :192-201),
## ended at update_view_1.gml:113-142 / :247-276. Constants g_Create.gml:210-212.
const CATCHUP_DURATION_MIN := 16     # g_Create.gml:210 ViewCatchUp_duration_MIN
const CATCHUP_DURATION_MAX := 48     # g_Create.gml:211 ViewCatchUp_duration_MAX
const CATCHUP_DIST2 := 3             # g_Create.gml:212 ViewCatchUp_DIST2
static var catchup_state := 0        # bits 1/2 = x right/left, 4/8 = y down/up
static var cu_x_start := 0
static var cu_x_end := 0
static var cu_x_distance := 0
static var cu_x_time := 0
static var cu_x_duration := 0
static var cu_y_start := 0
static var cu_y_end := 0
static var cu_y_distance := 0
static var cu_y_time := 0
static var cu_y_duration := 0
## update_view_1.gml:130 / :264 `g.pc_lock = 0` at a catch-up end: GmView owns
## no PC, so it raises this and main clears player.pc_lock (consume_pc_unlock).
static var pc_unlock_pending := false


## g_Room_Start.gml:315-342: room_width/height <- tile file, snapped DOWN to
## 256 multiples, min 256; rm_pages_y = rm_h >> 8; view_y_page_max = pages-1;
## rm_is_bottom_page_locked (_View_Data & 1) -> view_y_page_min = page_max.
## view_lock_rm/view_lock reset at :198-199. The camera itself is placed by
## the first update() once the PC stands at its spawn (:758-782).
static func room_start(room_w_px: int, room_h_px: int, view_data: int) -> void:
	rm_w = maxi(256, (room_w_px >> 8) << 8)
	rm_h = maxi(256, (room_h_px >> 8) << 8)
	rm_pages_y = rm_h >> 8
	view_y_page_min = 0
	view_y_page_max = rm_pages_y - 1
	var lock := clampi(view_data, 0, 3)                 # rm_is_bottom_page_locked.gml:2-3
	if lock & 1:
		view_y_page_min = view_y_page_max
	view_lock_rm = 0
	view_lock = 0
	view_at_rm_edge = 0
	w = VIEW_W
	h = VIEW_H
	_view_data = lock
	needs_snap = true
	catchup_clear()                                     # g_Room_Start.gml:25-37


## The room's view stands on its bottom page (view_lock_rm & 12), as snap() will find it.
static func rows_locked() -> bool:
	return (_view_data & 1) != 0 or VIEW_H > rm_h


## g_Room_Start.gml:25-37 (and g_Create.gml:204-222): every ViewCatchUp global
## back to 0.
static func catchup_clear() -> void:
	catchup_state = 0
	cu_x_start = 0
	cu_x_end = 0
	cu_x_distance = 0
	cu_x_time = 0
	cu_x_duration = 0
	cu_y_start = 0
	cu_y_end = 0
	cu_y_distance = 0
	cu_y_time = 0
	cu_y_duration = 0
	pc_unlock_pending = false


## ViewCatchUp_init.gml case 2 (:30-61), pc_x/pc_y = the PC centre (pc.x/y).
## An axis arms only when the PC is off the view centre on a side whose
## view_lock bit is clear; duration = clamp(floor(|distance| / DIST2), MIN, MAX).
## State bits are OR'd (never cleared here -- update() clears them).
static func catchup_init(pc_x: int, pc_y: int) -> void:
	if (pc_x > xc() and not (view_lock & 1)) or (pc_x < xc() and not (view_lock & 2)):
		catchup_state |= 1 if pc_x > xc() else 2
		cu_x_start = xc()
		cu_x_end = pc_x
		cu_x_distance = cu_x_end - cu_x_start
		cu_x_time = 0
		cu_x_duration = clampi(absi(cu_x_distance) / CATCHUP_DIST2,
			CATCHUP_DURATION_MIN, CATCHUP_DURATION_MAX)
	if (pc_y > yc() and not (view_lock & 4)) or (pc_y < yc() and not (view_lock & 8)):
		catchup_state |= 4 if pc_y > yc() else 8
		cu_y_start = yc()
		cu_y_end = pc_y
		cu_y_distance = cu_y_end - cu_y_start
		cu_y_time = 0
		cu_y_duration = clampi(absi(cu_y_distance) / CATCHUP_DIST2,
			CATCHUP_DURATION_MIN, CATCHUP_DURATION_MAX)


## ease_in_out.gml:1-11, verbatim GM real (double) arithmetic: the view ease
## is GM's own float math, floored by the caller (update_view_1.gml:60/:194).
static func ease_in_out(start: int, distance: int, time: int, duration: int) -> float:
	var t := float(time)
	t /= (float(duration) / 2.0)
	if t < 1.0:
		return ((float(distance) / 2.0) * t * t) + float(start)
	t -= 1.0
	return ((-float(distance) / 2.0) * ((t * (t - 2.0)) - 1.0)) + float(start)


## main: apply a pending update_view_1 `g.pc_lock = 0` (returns true once).
static func consume_pc_unlock() -> bool:
	var r := pc_unlock_pending
	pc_unlock_pending = false
	return r


## g_Room_Start.gml:758-782 with the PC at its spawn centre (pc_x, pc_y):
## rm_set_cam_1a.gml (view_dir 1/1, clamp(pc-viewW_/H_, cam min, cam max)),
## then _View_Data&1 || viewH>rm_h -> yt = rm_h-PAD_YB-viewH, lock_rm |= 12,
## page_min = page_max; _View_Data&2 || viewW>rm_w || rm_pages_x==2 ->
## xl = rm_w_-viewW_, lock_rm |= 3.
static func snap(pc_x: int, pc_y: int) -> void:
	view_lock_rm = 0                                    # g_Room_Start.gml:199
	view_lock = 0                                       # :198
	view_dir_x = 1
	view_dir_y = 1
	w = VIEW_W
	h = VIEW_H
	set_camera_xy(GameObj.gm_clamp(pc_x - (w >> 1), cam_xl_min(), cam_xl_max()),
		GameObj.gm_clamp(pc_y - (h >> 1), cam_yt_min(), cam_yt_max()))
	if (_view_data & 1) or h > rm_h:
		set_camera_xy(xl, rm_h - VIEW_PAD_YB - h)
		view_lock_rm |= 12
		view_lock |= view_lock_rm
		view_y_page_min = view_y_page_max
	if (_view_data & 2) or w > rm_w or (rm_w >> 8) == 2:
		set_camera_xy((rm_w >> 1) - (w >> 1), yt)
		view_lock_rm |= 3
		view_lock |= view_lock_rm
	_last_pc_x = pc_x
	_last_pc_y = pc_y
	pc_view_xl_dist = pc_x - xl
	pc_view_yt_dist = pc_y - yt
	needs_snap = false


static func set_camera_xy(x: int, y: int) -> void:   # set_camera_xy.gml:1-2
	xl = x
	yt = y


# ---- accessors (viewXL.gml .. viewH_.gml) ----------------------------------
static func xr() -> int:      # viewXR.gml
	return xl + w


## get_menu_x.gml, as a screen x: the menus' left edge, on the room's 16 px grid.
static func menu_x() -> int:
	return (((xc() - 8) >> 4) << 4) + (56 if rm_w >= 512 else 0) - xl


static func xc() -> int:      # viewXC.gml
	return xl + (w >> 1)


static func yb() -> int:      # viewYB.gml
	return yt + h


static func yc() -> int:      # viewYC.gml
	return yt + (h >> 1)


static func rect() -> Rect2i:
	return Rect2i(xl, yt, w, h)


# ---- room clamps (cam_*.gml) ------------------------------------------------
static func cam_xl_min() -> int:    # cam_xl_min.gml:1-5
	if rm_w < w or (view_lock_rm & 3):
		return (rm_w >> 1) - (w >> 1)
	return 0


static func cam_xl_max() -> int:    # cam_xl_max.gml:1-5
	if (view_lock_rm & 3) or rm_w < w:
		return (rm_w >> 1) - (w >> 1)
	return rm_w - w


static func cam_xr_max() -> int:    # cam_xr_max.gml
	return cam_xl_max() + w


static func cam_yt_max() -> int:    # cam_yt_max.gml:1-3
	var yb_ := (view_y_page_max + 1) << 8
	yb_ = mini(yb_, rm_h - VIEW_PAD_YB)
	return yb_ - h


static func cam_yt_min() -> int:    # cam_yt_min.gml:1-25
	var y: int
	if view_y_page_max - view_y_page_min:
		if not view_y_page_min:
			y = VIEW_PAD_YT
		else:
			y = ((view_y_page_min + 1) << 8) - h
			if (view_y_page_min + 1) == view_y_page_max:
				y -= VIEW_PAD_YB
	else:
		y = ((view_y_page_min + 1) << 8) - h
		if (view_y_page_max + 1) == rm_pages_y:
			y -= VIEW_PAD_YB
	return y


static func cam_yb_max() -> int:    # cam_yb_max.gml
	return cam_yt_max() + h


static func cam_yb_min() -> int:    # cam_yb_min.gml
	return cam_yt_min() + h


# ---- per-tick follow (update_view_1.gml, ViewCatchUp_VER 2) ------------------
## One update_view_1 call. pc_x/pc_y = the PC's GM centre (x = xl + 8,
## y = yt + 16). x_change/y_change = displacement since the previous call
## (GM zeroes them at :283-284; A1 resets at frame start). The ViewCatchUp
## VER 2 ease (:58-67/:192-201) replaces the follow step while a duration is
## live; its end test (:113-142/:247-276) runs right after the move.
static func update(pc_x: int, pc_y: int) -> void:
	if needs_snap:
		snap(pc_x, pc_y)
		return
	var x_change := pc_x - _last_pc_x
	var y_change := pc_y - _last_pc_y
	_last_pc_x = pc_x
	_last_pc_y = pc_y
	if x_change != 0:
		pc_x_change_dir = 1 if x_change > 0 else -1       # set_xy.gml:3-6
	if y_change != 0:
		pc_y_change_dir = 1 if y_change > 0 else -1       # set_xy.gml:7-10
	# GML truthiness (> 0.5): x_change_dir -1 and 0 are both falsy
	var x_dir_t := pc_x_change_dir > 0
	var y_dir_t := pc_y_change_dir > 0
	var dir_bits := 0                                     # :4-12
	if x_change != 0:
		dir_bits |= (1 << (0 if x_dir_t else 1))
	if y_change != 0:
		dir_bits |= (4 << (0 if y_dir_t else 1))
	view_at_rm_edge = 0                                   # :13
	if cam_xl_max() - cam_xl_min() == 0:                  # :14-17 !cam_xl_range()
		view_at_rm_edge |= 3
	if not (view_at_rm_edge & 3) and not (view_lock & 3 & dir_bits):   # :18
		if (cam_xr_max() - xr()) <= EDGE_PAD_X:           # :22-28
			if x_dir_t or pc_view_xl_dist > (w >> 1):
				view_at_rm_edge |= 1
		if (xl - cam_xl_min()) <= EDGE_PAD_X:             # :29-35
			if (not x_dir_t) or pc_view_xl_dist < (w >> 1):
				view_at_rm_edge |= 2
		if USE_SMOOTH_CAM_X or not (view_at_rm_edge & 3):   # :36
			var diff := 0
			if cu_x_duration and cu_x_duration > cu_x_time:   # :58-67 VER 2 ease
				diff = floori(ease_in_out(cu_x_start, cu_x_distance, cu_x_time, cu_x_duration)) - xc()
				cu_x_time += 1
				if cu_x_time >= cu_x_duration:
					diff = cu_x_end - xc()
			else:
				diff = _view_1a(x_change, USE_SMOOTH_CAM_X, pc_x, xc())   # :70
			if diff != 0:                                 # :74-83
				var prev := xl
				set_camera_xy(GameObj.gm_clamp(xl + diff, cam_xl_min(), cam_xl_max()), yt)
				if prev != xl:
					view_dir_x = signi(xl - prev)
			if cu_x_duration:                             # :113-131 VER 2 end
				if cu_x_duration <= cu_x_time or pc_x == xc() \
						or (xl - cam_xl_min()) <= EDGE_PAD_X or (cam_xr_max() - xr()) <= EDGE_PAD_X:
					if (xl - cam_xl_min()) <= EDGE_PAD_X:
						view_at_rm_edge |= 2
					elif (cam_xr_max() - xr()) <= EDGE_PAD_X:
						view_at_rm_edge |= 1
					cu_x_start = 0
					cu_x_end = 0
					cu_x_distance = 0
					cu_x_time = 0
					cu_x_duration = 0
					pc_unlock_pending = true              # :130 g.pc_lock = 0
			if not cu_x_duration:                         # :133-142
				catchup_state &= ~3
	if cam_yt_max() - cam_yt_min() == 0:                  # :148-151 !cam_yt_range()
		view_at_rm_edge |= 12
	if not (view_at_rm_edge & 12) and not (view_lock & 12 & dir_bits):   # :152
		if (cam_yb_max() - yb()) <= 0:                    # :156-162 (_pad 0)
			if y_dir_t or pc_view_yt_dist > (h >> 1):
				view_at_rm_edge |= 4
		if (yt - cam_yt_min()) <= 0:                      # :163-169
			if (not y_dir_t) or pc_view_yt_dist < (h >> 1):
				view_at_rm_edge |= 8
		if USE_SMOOTH_CAM_Y or not (view_at_rm_edge & 12):   # :170
			var diff := 0
			if cu_y_duration and cu_y_duration > cu_y_time:   # :192-201 VER 2 ease
				diff = floori(ease_in_out(cu_y_start, cu_y_distance, cu_y_time, cu_y_duration)) - yc()
				cu_y_time += 1
				if cu_y_time >= cu_y_duration:
					diff = cu_y_end - yc()
			else:
				diff = _view_1a(y_change, USE_SMOOTH_CAM_Y, pc_y, yc())   # :204
			if diff != 0:                                 # :208-217
				var prev := yt
				set_camera_xy(xl, GameObj.gm_clamp(yt + diff, cam_yt_min(), cam_yt_max()))
				if prev != yt:
					view_dir_y = signi(yt - prev)
			if cu_y_duration:                             # :247-265 VER 2 end (_pad 0)
				if cu_y_duration <= cu_y_time or pc_y == yc() \
						or (yt - cam_yt_min()) <= 0 or (cam_yb_max() - yb()) <= 0:
					if (yt - cam_yt_min()) <= 0:
						view_at_rm_edge |= 8
					elif (cam_yb_max() - yb()) <= 0:
						view_at_rm_edge |= 4
					cu_y_start = 0
					cu_y_end = 0
					cu_y_distance = 0
					cu_y_time = 0
					cu_y_duration = 0
					pc_unlock_pending = true              # :264 g.pc_lock = 0
			if not cu_y_duration:                         # :267-276
				catchup_state &= ~12


## update_view_1a.gml: smooth -> round(|pc - view centre| / 5) toward the PC
## (GM round is banker's, but an integer / 5 never lands on .5, so (d+2)/5 is
## exact); non-smooth -> the PC's own displacement this frame.
static func _view_1a(change: int, smooth: bool, pc_v: int, view_c: int) -> int:
	if smooth:
		if pc_v == view_c:
			return 0
		var d := absi(pc_v - view_c)
		return ((d + 2) / 5) * signi(pc_v - view_c)
	return change


## PC_update_2 -> PC_update_2a -> GO_update_cam_vars.gml:3-4 at the end of A2.
static func pc_cam_vars(pc_x: int, pc_y: int) -> void:
	pc_view_xl_dist = pc_x - xl
	pc_view_yt_dist = pc_y - yt


## True when the PC moved since the last update() (g_Step_A2.gml:43 gate for
## the post-pump update_view_1).
static func pc_moved(pc_x: int, pc_y: int) -> bool:
	return pc_x != _last_pc_x or pc_y != _last_pc_y


# ---- on-screen predicates -----------------------------------------------------
## rectInView.gml -> rectInRect.gml (strict overlap with the view rect).
static func rect_in_view(x: int, y: int, rw: int, rh: int) -> bool:
	return x < xl + w and y < yt + h and x + rw > xl and y + rh > yt


## GO_update_ocs.gml:1-51 — the off-camera-state bits for an instance with
## GM centre (x, y) and placement dims (ww, hh). Bits: 4 = centre x off,
## 8/2 = inner left/right sample off, 16/1 = left/right edge off (x off when
## `>= viewXR || <= viewXL`); 128 top, 64 centre, 32 bottom off the view
## grown by 8 px vertically (asymmetric GM bounds kept verbatim).
static func ocs(x: int, y: int, ww: int, hh: int) -> int:
	var o := 0
	var ww_ := ww >> 1
	var hh_ := hh >> 1
	var vxl := xl
	var vxr := xr()
	for i in 3:
		var x_off := 0
		match i:
			0:
				x_off = ww_
			1:
				x_off = 8 >> (1 if ww == 8 else 0)
			2:
				x_off = 0
		var sx := (x - ww_) + x_off                       # :19-23
		if sx >= vxr or sx <= vxl:
			o |= (4 << i)
		sx = (x + ww_) - x_off                            # :28-32
		if sx >= vxr or sx <= vxl:
			o |= (4 >> i)
	var y_t := yt - 8                                     # :38-39
	var y_b := yb() + 8
	if (y - hh_) >= y_b or (y - hh_) < y_t:               # :40-43
		o |= 128
	if (y + hh_) <= y_t or (y + hh_) > y_b:               # :44-47
		o |= 32
	if y < y_t or y > y_b:                                # :48-51
		o |= 64
	return o


static func ocs_h1(o: int) -> bool:     # ocsH1.gml: any x sample on-screen
	return (o & 31) < 31


static func ocs_h2(o: int) -> bool:     # ocsH2.gml
	return not (o & 24) or not (o & 3)


static func ocs_h3(o: int) -> bool:     # ocsH3.gml: every x sample on-screen
	return (o & 31) == 0


static func ocs_h4(o: int) -> bool:     # ocsH4.gml: centre x on-screen
	return not (o & 4)


static func ocs_v1(o: int) -> bool:     # ocsV1.gml: any y sample on-screen
	return (o & 224) < 224


static func ocs_v2(o: int) -> bool:     # ocsV2.gml
	return not (o & 32) or not (o & 128)


static func ocs_v3(o: int) -> bool:     # ocsV3.gml: every y sample on-screen
	return (o & 224) == 0


static func ocs_hv1(o: int) -> bool:    # ocsHV1.gml: ocsH1 && ocs < 224
	return ocs_h1(o) and o < 224


static func ocs_hv2(o: int) -> bool:    # ocsHV2.gml
	return ocs_h2(o) and o < 224


static func ocs_hv3(o: int) -> bool:    # ocsHV3.gml: !(ocs&4) && ocs < 224
	return not (o & 4) and o < 224


static func ocs_hv4(o: int) -> bool:    # ocsHV4.gml
	return ocs_h3(o) and ocs_v3(o)
