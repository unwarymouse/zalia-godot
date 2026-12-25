class_name ChallengeIntermittent
extends GameObj
## GM Challenge_IntermittentPlatformSequence (obj 262; _init/_update/_draw): rock
## platforms that wave in and out of the SHARED room solid grid as the PC crosses.
## A pure traversal hazard — NO completion state, NO award. The platform IS the
## grid: ANIM_IN writes value 1 (TID_SOLID1, full solid) into global.dg_solid over
## a CLMS×ROWS tile block; ANIM_OUT clears it back to 0. The PC collides via the
## normal tile-solid path (no per-instance body).
##
## Cadence (_init _CASE=3, hard-coded — NOT the spawn ver): TELL 24 / ANIM 24 /
## FULL 144, DUR_START 128, DUR_SLEEP 255 (init L22-34). The spawn `ver` only
## selects the platform TABLE: ver 3 (EastA_109) = 11 platforms (case 3, an
## incremental `_a++` build — the research doc's "12" was the dead case-1 test
## table; both extracted/ and ZALiA-src agree on 11), ver 2 (WestA_071) = 9
## (case 2). Tables are transcribed verbatim below (CLM,ROW,CLMS,ROWS, hex→dec).
##
## Wave (_update.gml:57-83): seq_dir 1 runs from the first platform to the last, seq_dir -1
## (false in GML, where only > 0.5 is true) from the last to the first. The head of the
## wave wakes by its own timer, the others when the one before them (`_idx - seq_dir`) is
## FULL with 32+TELL+ANIM = 80 or less left. Direction reversal (:1-54): when the PC's BodyHB
## overlaps the left rect (dir 1) or right rect (dir -1) of the platform field and seq_dir
## differs, and no active platform is on-screen, seq_dir flips and the new head is armed with
## DUR_START.
##
## Large-room row shift (init L401-407): bottom-locked tall rooms (_View_Data & 1
## && rm_row0) add rm_row0 to every platform ROW. EastA_109 is 64 rows tall
## (2 pages) → rm_row0 = 32; WestA_071 is 32 rows → 0.
##
## Dark gate (_draw L4-8): HIDDEN_TYPE 1 (extra "HIDDEN1") + rm_brightness 0 →
## draw nothing (still solid — invisible platforms in dark rooms).

enum St { NONE, SLEEP, TELL, ANIM_IN, ANIM_OUT, FULL }   # init L2-7 (_a from 1)

const DUR_TELL := 24             # init _CASE=3 L23 ($18)
const DUR_ANIM := 24             # L24 ($18)
const DUR_FULL := 144            # L25 ($90)
const DUR_START := 128           # L33 ($80)
const DUR_SLEEP := 255           # L34 ($FF)
const WAKE_WINDOW := 32 + (DUR_TELL + DUR_ANIM)   # update L108: $20+(TELL+ANIM)=80

const SPR_A := "spr_Platform_Rock_01a"   # 589 (full)
const SPR_B := "spr_Platform_Rock_01b"   # 590
const SPR_C := "spr_Platform_Rock_01c"   # 591

# ver-2 table (case 2, 9 platforms): [CLM, ROW, CLMS, ROWS]
const TABLE_V2 := [
	[0x2C, 0x0F, 2, 2], [0x2F, 0x13, 2, 2], [0x33, 0x17, 2, 2],
	[0x37, 0x14, 2, 2], [0x3A, 0x10, 2, 2], [0x3E, 0x14, 4, 2],
	[0x44, 0x18, 4, 2], [0x4A, 0x18, 2, 2], [0x50, 0x14, 4, 2],
]
# ver-3 table (case 3, 11 platforms): [CLM, ROW, CLMS, ROWS]
const TABLE_V3 := [
	[0x1C, 0x14, 4, 2], [0x24, 0x14, 2, 2], [0x28, 0x14, 2, 2],
	[0x30, 0x10, 2, 2], [0x35, 0x10, 2, 2], [0x3D, 0x0C, 2, 2],
	[0x42, 0x08, 2, 2], [0x46, 0x03, 2, 2], [0x4D, 0x07, 2, 2],
	[0x50, 0x0C, 2, 2], [0x53, 0x11, 2, 2],
]

var ver := 3
var hidden_type := 0
var seq_dir := 1
var row0 := 0
var main_ref: Node = null
var _row_depth := false          # the spawn row carries its own _Depth
var bgr_material: Material = null

# per-platform parallel state (col meanings from dg_platform props 0..6)
var p_state: Array[int] = []
var p_timer: Array[int] = []
var p_clm: Array[int] = []
var p_row: Array[int] = []
var p_clms: Array[int] = []
var p_rows: Array[int] = []
# dg_restart: two rects [dir, x_px, w_px]  (y=0, h=rm_h — full height)
var r_dir: Array[int] = []
var r_x: Array[int] = []
var r_w: Array[int] = []
var _owned := PackedInt32Array()   # solid cells this object set to 1
var _inited := false
var _tex := {}


static func make(s: Dictionary) -> ChallengeIntermittent:
	var c := ChallengeIntermittent.new()
	c.ver = int(s.get("ver", 3))
	# HIDDEN_TYPE (init L39-49): extra "HIDDEN" + hex -> type
	for e in s.get("extras", []):
		var es := str(e)
		if es.begins_with("HIDDEN"):
			var suf := es.substr(6)
			c.hidden_type = suf.hex_to_int() if suf != "" else 0
	# depth 0: the Challenge object's default (objects.json Depth 0; neither
	# Challenge_create.gml:7-19 nor Challenge_init / ..._init sets one) —
	# behind every sprite, in front of the room's BG tile layers. Resolved per
	# scene in _enter_tree (RenderLayers.z_for_gm_depth); a row _Depth (main's
	# _apply_spawn_z) wins.
	c._row_depth = s.has("depth")
	for n in [SPR_A, SPR_B, SPR_C]:
		c._tex[n] = load("res://assets/enemies/%s_0.png" % n)
	return c


func _enter_tree() -> void:
	if _row_depth:
		return
	var scene_root: Node = main_ref.get("current") if main_ref != null else null
	z_index = RenderLayers.z_for_gm_depth(0, SpikeTrapD.z_for_gm_depth(scene_root, 0, -1))


func _ready() -> void:
	if bgr_material != null:
		material = bgr_material


## Build the platform table + restart rects from the ver, applying the row0 shift.
func _build() -> void:
	var table: Array = TABLE_V3 if ver == 3 else TABLE_V2
	for i in table.size():
		var t: Array = table[i]
		p_state.append(St.SLEEP)
		p_timer.append(DUR_START if i == 0 else 0)   # only platform 0 armed
		p_clm.append(int(t[0]))
		p_row.append(int(t[1]) + row0)               # init L401-407 row shift
		p_clms.append(int(t[2]))
		p_rows.append(int(t[3]))
	var rm_w := solid_w << 3
	# dg_restart rect0 (dir 1) = left of the first platform (init L310-314 / L209-211)
	r_dir.append(1)
	r_x.append(0)
	r_w.append((p_clm[0] << 3) - 0)
	# rect1 (dir -1) = right of the last platform to the room edge
	var last := p_clm.size() - 1
	var x1 := (p_clm[last] << 3) + (p_clms[last] << 3)
	r_dir.append(-1)
	r_x.append(x1)
	r_w.append(rm_w - x1)


func place_px(_px: int, _py: int) -> void:
	position = Vector2.ZERO           # draws in absolute room coords (spawn x=y=0)


## GM rectInView (rectInView.gml -> rectInRect.gml): strict overlap of a
## room-space rect with the CLAMPED GM view (GmView — room edges, the 512-room
## centre pin and the page lock applied; never the raw camera target). The
## update test (update L23/L114/L130) reads the view main set after the PC
## step (g_Step_A2.gml:28); the draw cull (draw L20) the frame-end view.
func _in_view(x: int, y: int, w: int, h: int) -> bool:
	return GmView.rect_in_view(x, y, w, h)


func _rect_overlap(ax: int, ay: int, aw: int, ah: int, bx: int, by: int, bw: int, bh: int) -> bool:
	return ax < bx + bw and ax + aw > bx and ay < by + bh and ay + ah > by


func _write_block(i: int, val: int) -> void:
	if solid.is_empty():
		return
	var clm: int = p_clm[i]
	var row: int = p_row[i]
	for cy in range(row, row + p_rows[i]):
		for cx in range(clm, clm + p_clms[i]):
			if cx < 0 or cx >= solid_w or cy < 0 or cy >= solid_h:
				continue
			var idx := cy * solid_w + cx
			solid[idx] = val
			if val != 0:                       # g.dg_RmTile_TempSolid (update.gml:111 / :152)
				GameObj.temp_solid[idx] = true
			else:
				GameObj.temp_solid.erase(idx)
			if val != 0:
				if not _owned.has(idx):
					_owned.append(idx)


func tick(player: Player) -> void:
	if not _inited:
		_inited = true
		_build()
	var count := p_clm.size()
	var rm_h := solid_h << 3

	# --- restart logic (update L8-62): PC at an edge rect flips seq_dir ---------
	if player != null:
		var pb := player.body_box()
		for _i in range(r_dir.size() - 1, -1, -1):
			var rd: int = r_dir[_i]
			if seq_dir != rd and _rect_overlap(r_x[_i], 0, r_w[_i], rm_h,
					int(pb.position.x), int(pb.position.y), int(pb.size.x), int(pb.size.y)):
				var ready := true
				for _j in range(count - 1, -1, -1):
					if p_state[_j] == St.SLEEP:
						continue
					var px: int = p_clm[_j] << 3
					var py: int = p_row[_j] << 3
					var pw: int = p_clms[_j] << 3
					var ph: int = p_rows[_j] << 3
					if not _in_view(px, py, pw, ph):
						p_state[_j] = St.SLEEP     # off-screen -> sleep (don't wake others)
						p_timer[_j] = 0
					else:
						ready = false
				if not ready:
					break
				seq_dir = rd
				var idx := 0 if seq_dir > 0 else count - 1      # update.gml:41-48
				if p_timer[idx] == 0 or p_timer[idx] > DUR_START:
					p_timer[idx] = DUR_START
				break

	# --- the wave (update L80-236) --------------------------------------------
	for _i in count:
		var idx := _i if seq_dir > 0 else count - 1 - _i    # update.gml:60-67
		if p_timer[idx] > 0:
			p_timer[idx] -= 1
		match p_state[idx]:
			St.SLEEP:
				if _i == 0:
					if p_timer[idx] == 0:
						p_state[idx] = St.TELL
						p_timer[idx] = DUR_TELL
				else:
					var nb := idx - seq_dir        # neighbor = idx + (-seq_dir)
					if nb >= 0 and nb < count and p_state[nb] == St.FULL \
							and p_timer[nb] <= WAKE_WINDOW:
						p_state[idx] = St.TELL
						p_timer[idx] = DUR_TELL
			St.TELL:
				if p_timer[idx] == 0:
					p_state[idx] = St.ANIM_IN
					p_timer[idx] = DUR_ANIM
			St.ANIM_IN:
				if p_timer[idx] == 0:
					_write_block(idx, 1)           # TID_SOLID1 into the shared grid
					if _in_view(p_clm[idx] << 3, p_row[idx] << 3,
							p_clms[idx] << 3, p_rows[idx] << 3):
						GameAudio.play("_BlockBreak")
					p_state[idx] = St.FULL
					p_timer[idx] = DUR_FULL
			St.FULL:
				if p_timer[idx] == 0:
					if _in_view(p_clm[idx] << 3, p_row[idx] << 3,
							p_clms[idx] << 3, p_rows[idx] << 3):
						GameAudio.play("_BridgeCrumble")
					p_state[idx] = St.ANIM_OUT
					p_timer[idx] = DUR_ANIM
			St.ANIM_OUT:
				if p_timer[idx] == 0:
					_write_block(idx, 0)           # clear solids back to 0
					p_state[idx] = St.SLEEP
					p_timer[idx] = DUR_SLEEP if _i == 0 else 0   # DUR_SLEEP*!_i

	queue_redraw()


func _exit_tree() -> void:
	if not solid.is_empty():
		for idx in _owned:
			if idx >= 0 and idx < solid.size():
				solid[idx] = 0
	_owned.clear()


func _draw() -> void:
	# dark gate (draw L4-8): HIDDEN_TYPE 1 + dark room -> nothing (still solid)
	if main_ref != null and int(main_ref.get("rm_brightness")) == 0 and hidden_type == 1:
		return
	for i in p_clm.size():
		var x: int = p_clm[i] << 3
		var y: int = p_row[i] << 3
		var w: int = p_clms[i] << 3
		var h: int = p_rows[i] << 3
		if not _in_view(x, y, w, h):
			continue
		var spr := ""
		var tmr: int = p_timer[i]
		match p_state[i]:
			St.ANIM_IN:
				if tmr < 12: spr = SPR_C
				if tmr < 9:  spr = SPR_B
				if tmr < 4:  spr = SPR_A
			St.FULL:
				spr = SPR_A if (tmr >= 0x40 or (tmr & 0x08)) else SPR_B
			St.ANIM_OUT:
				if tmr > DUR_ANIM - 14: spr = SPR_C
				if tmr > DUR_ANIM - 12: spr = SPR_B
				if tmr > DUR_ANIM - 6:  spr = SPR_A
		if spr == "":
			continue
		var t: Texture2D = _tex.get(spr)
		if t == null:
			continue
		var n: int = p_clms[i] >> 1                 # CLMS>>1 = 16px rocks
		for j in n:
			draw_texture_rect(t, Rect2(x + (j << 4), y, 16, 16), false)
