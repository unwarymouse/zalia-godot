class_name ChallengeSwitch
extends Node2D
## GM obj 264 Challenge_SwitchB — the pressure-plate consumer
## (Challenge_SwitchB_init/update). Polls every SwchB in the room:
##  - ver 3 (PalcZ_004): while ALL plates are pressed the room's exit-0
##    doorway OPENS; releasing re-closes it (complete toggles both ways).
##    The doorway starts CLOSED — its data_exit row is authored open=0
##    (extracted + enforced game-wide since session 21; this object toggles
##    the runtime state via Main.closed_exits and Main.opened_exits).
##  - ver 1 (MazIs_160/170): a LockedDoor (198, ver 3) stands at the
##    challenge's spot; all plates pressed ONCE latches complete until
##    a file is loaded (f.dm_challenges) and opens the door.
## Ceremony on every change (update STATE_CHANGING1-3): pc_lock, 32 frames
## (DUR_DELAY2), the door action (+_Open_LockedDoor for ver 3), 16 frames
## (DUR_DELAY3), unlock, then three more frames (COMPLETE1, COMPLETE2, COMPLETE)
## before ver 3 looks at the plates again (:143-182).
##  - ver 4 (MazIs_156/167): the plate-controlled WATERFALL recede. GM's init
##    (Challenge_SwitchB_init.gml:109-213) finds the tile layer whose name
##    contains "LIQUID_03", scans it into per-fall rect records (two per room:
##    XL 176 / 256, YT 280, 32 wide x 232 tall — cols 22-25 & 32-35 x rows
##    35-63, verified in both rooms' tile json), then `tile_layer_delete`s the
##    WHOLE layer (:210) and re-renders the falls procedurally (draw.gml).
##    Ceremony: CHANGING1 only syncs the plates' `complete` (update:106-109 —
##    the dm_challenges persist is COMMENTED OUT, so ver 4 is one-shot PER
##    VISIT, no latch), CHANGING2 has NO ver-4 action and NO sound (:128-155),
##    and STATE_COMPLETE has no ver-4 reset (:226-242) — the state machine
##    PARKS (St.DONE) and the recede driver (update:289-314) runs forever
##    after: while cur_w > 2, every 8th frame (counter1&7) width -2 shrinking
##    toward center; then the top edge sinks 1+(counter1&1) px/f until the
##    height hits EXACTLY 0 -> inactive (:309 — a parity that skips 0 never
##    deactivates; GM quirk, ported verbatim). Burning tiles
##    inside a fall go out (:184-220).
##    LIQUID_03's hazard code 174 has no gameplay consumer (player.gd drowns
##    on 172 only) so the recede mutates NO grids — draw-state only.
## Ver 2 has ZERO spawns game-wide (unused content — RESEARCH_EXTRACTOR_V2
## §3.0); Challenge_BlockConfiguration ver 2 lives in challenge_blockconfig.gd.

const DUR_DELAY2 := 32
const DUR_DELAY3 := 16
const WATER_TSRC1 := 0xF0        # init:115 (lip stamps TSRC1+2 = $F2, draw:55)
const WATER_TSRC2 := 0xF8        # init:116 (body tile, draw:90)

## DONE = STATE_COMPLETE
enum St { IDLE, LOCK, ACT, UNLOCK, DONE, COMPLETE1, COMPLETE2 }

var ver := 3
var complete := false
var scene_key := ""
var spawn_i := -1
var st: int = St.IDLE
var timer := 0
var main_ref: Node = null           # owns closed_exits and opened_exits (ver 3)
var exit_name := ""                 # the exit-0 doorway (ver 3)
var exit_rect := Rect2()            # doorway px rect (draw anchor)
var locked_door: LockedDoor = null  # ver 1
var _plates_override: Array = []    # probe hook (group queries need a tree)
var _pinned := false                # ver-1 restore: plates pinned once

# --- ver 4 waterfall state ---------------------------------------------------
## per-fall records (GM Water_dm): {xl, yt, clms, rows, w, h, cur_w, cur_h,
## cur_xl, cur_yt, active, tex}
var water: Array = []
var _v4_ready := false
var _liquid_layer: TileMapLayer = null
var _lip_tex: Texture2D = null

static var _tex_open: Texture2D
static var _tex_closed: Texture2D


static func make(v: int) -> ChallengeSwitch:
	var c := ChallengeSwitch.new()
	c.ver = v
	if _tex_open == null:
		_tex_open = load("res://assets/enemies/spr_Doorway01_1_0.png")
		_tex_closed = load("res://assets/enemies/spr_Doorway01_Closed01_0.png")
	c.z_index = 21
	return c


func place_px(px: int, py: int) -> void:
	position = Vector2(px, py)


## Ver 3: adopt the exit-0 doorway. The data_exit open flag is 0, so the
## doorway starts CLOSED unless the plates already hold it (they can't on a
## fresh entry — plates start unpressed).
func adopt_exit(nm: String, rect: Rect2) -> void:
	exit_name = nm
	exit_rect = rect
	position = rect.position
	_set_exit_open(false)


func _set_exit_open(open: bool) -> void:
	if main_ref == null or exit_name == "":
		return
	if open:
		main_ref.closed_exits.erase(exit_name)
		main_ref.opened_exits[exit_name] = true    # its own flag says shut
	else:
		main_ref.opened_exits.erase(exit_name)
		main_ref.closed_exits[exit_name] = true


func _plates() -> Array:
	if not _plates_override.is_empty():
		return _plates_override
	if is_inside_tree():
		return get_tree().get_nodes_in_group("plates")
	return []


func _all_pressed() -> bool:
	var ps := _plates()
	if ps.is_empty():
		return false
	for p in ps:
		if not p.pressed:
			return false
	return true


func tick(player: Player) -> void:
	if ver == 4:
		if not _v4_ready:
			# lazy in-game init: the scene root holds the tile layers
			var sroot: Node = main_ref.get("current") if main_ref != null else null
			setup_ver4(sroot)
	_machine(player)
	# burnable-extinguish coupling (Challenge_SwitchB_update.gml:184-220):
	# EVERY frame — not just while receding — any burning bush inside an
	# ACTIVE fall's CURRENT rect (width > 8) is snuffed
	if ver == 4 and not water.is_empty():
		_ver4_extinguish()
	# the ver-4 recede driver runs AFTER the state machine, EVERY frame once
	# sub_state != IDLE (update:289-314) — including through the ceremony's
	# wait states and while parked in DONE (the machine's early returns must
	# not skip it)
	if ver == 4 and st != St.IDLE:
		_ver4_recede()
	queue_redraw()


## Challenge_SwitchB_update.gml:186-220: per active fall with cur_w > 8,
## zero every fire whose (x,y) sits in the fall's current rect (pointInRect).
func _ver4_extinguish() -> void:
	if _liquid_layer == null or not is_instance_valid(_liquid_layer):
		return
	var sroot := _liquid_layer.get_parent()
	if sroot == null:
		return
	var tw := sroot.get_node_or_null("TileWorld") as TileWorld
	if tw == null:
		return
	for wf in water:
		if wf.active and int(wf.cur_w) > 8:
			tw.extinguish_in_rect(Rect2(int(wf.cur_xl), int(wf.cur_yt),
				int(wf.cur_w), int(wf.cur_h)))


func _machine(player: Player) -> void:
	match st:
		St.IDLE:
			if ver == 1 and complete:
				if not _pinned:                   # restored-from-save entry:
					_pinned = true                # plates stay pressed (init)
					for p in _plates():
						p.set("complete", true)
				st = St.DONE                      # Challenge_SwitchB_init.gml: STATE_COMPLETE
				return
			var all := _all_pressed()
			var change := false
			if ver == 1:
				change = not complete and all
				complete = complete or all
			else:
				if complete != all:
					change = true
					complete = all
			if change:
				st = St.LOCK
		St.LOCK:
			# STATE_CHANGING1: lock the PC, persist, wait DUR_DELAY2
			if player != null:
				player.pc_lock = true
			if ver == 1 and complete:
				SaveGame.set_session_challenge(scene_key, spawn_i)
				for p in _plates():
					p.set("complete", true)
			elif ver == 4:
				# GM ver 4 only syncs the plates (update:106-107); the
				# dm_challenges persist is COMMENTED OUT (:108) — NO latch.
				for p in _plates():
					p.set("complete", complete)
			timer = DUR_DELAY2
			st = St.ACT
		St.ACT:
			if timer > 0:
				timer -= 1
				return
			# STATE_CHANGING2: the door action (ver 4: NO action, NO sound —
			# update:128-155 has no case 4)
			if ver == 1:
				if complete and locked_door != null and is_instance_valid(locked_door):
					locked_door.counter = -1
			elif ver != 4:
				_set_exit_open(complete)
				GameAudio.play("_Open_LockedDoor", self)
			timer = DUR_DELAY3
			st = St.UNLOCK
		St.UNLOCK:
			if timer > 0:
				timer -= 1
				return
			# STATE_CHANGING3: control back
			if player != null:
				player.pc_lock = false
			st = St.COMPLETE1
		St.COMPLETE1:
			st = St.COMPLETE2
		St.COMPLETE2:
			st = St.DONE
		St.DONE:
			# STATE_COMPLETE (:161-182): g.pc_lock = 0 on every frame in it. Ver 3 returns to
			# polling; ver 1 and 4 stay here (only ONE ceremony per visit).
			if player != null:
				player.pc_lock = false
			if ver == 3:
				st = St.IDLE


func _draw() -> void:
	if ver == 4:
		_draw_ver4()
		return
	# ver 3 doorway art (GM Exit doorway_spr: 716 open / 717 closed)
	if ver != 3 or exit_name == "":
		return
	var t := _tex_open if complete else _tex_closed
	if t != null:
		# bottom-anchor the 16x40 art to the doorway rect's floor
		draw_texture(t, Vector2(0, exit_rect.size.y - t.get_height()))


# ====================== ver 4: the waterfall recede ==========================

## Challenge_SwitchB_init.gml:109-213 — build the per-fall rect records from
## the "LIQUID_03" tile layer, then remove the layer (GM tile_layer_delete
## :210; the port HIDES it — the scene node persists across visits and a fresh
## ChallengeSwitch rebuilds full records on every entry, which IS GM's re-init).
## GM scans column-wise (:155-206): the first tile of a column starts a record
## (XL/YT), Clms = the run along that top row, Rows = the FIRST column's tile
## count, Width/Height = <<3, Current_* = full, Active = true, then the scan
## skips past the run's columns. (GM's page-locked YT branch (:143-152) is
## record-equivalent here: both rooms' falls live in rows 35-63 either way.)
func setup_ver4(scene_root: Node) -> void:
	_v4_ready = true
	water.clear()
	_liquid_layer = null
	if scene_root == null:
		return
	for c in scene_root.get_children():
		if c is TileMapLayer and str(c.name).contains("LIQUID_03"):
			_liquid_layer = c
			break
	if _liquid_layer == null:
		return
	# GO_depth_init(_depth-1) (:129): one slot NEARER the viewer than the layer
	z_index = _liquid_layer.z_index + 1
	# palette: the port tints tileset art with the LAYER material (GM redraws
	# under its default palidx PI_MOB1 via pal_swap_set, draw:100 — the port's
	# mob-swap shader targets sprite art, so the layer material is the
	# pipeline-correct equivalent: pixel-identical to the pre-delete render)
	material = _liquid_layer.material
	var used := {}
	var max_c := 0
	var max_r := 0
	for cell in _liquid_layer.get_used_cells():
		used[cell] = true
		max_c = maxi(max_c, cell.x)
		max_r = maxi(max_r, cell.y)
	var i := 0
	while i <= max_c:
		var rec := {}
		for j in max_r + 1:
			if used.has(Vector2i(i, j)):
				if rec.is_empty():
					rec = {"xl": i << 3, "yt": j << 3, "clms": 1, "rows": 0}
					var k := i + 1
					while used.has(Vector2i(k, j)):        # top-row run (:176-185)
						k += 1
					rec.clms = k - i
				rec.rows += 1                              # first column count (:190)
		if not rec.is_empty():
			rec["w"] = int(rec.clms) << 3
			rec["h"] = int(rec.rows) << 3
			rec["cur_w"] = rec.w
			rec["cur_h"] = rec.h
			rec["cur_xl"] = rec.xl
			rec["cur_yt"] = rec.yt
			rec["active"] = true
			rec["tex"] = null
			water.append(rec)
			i += int(rec.clms)                             # skip the run (:204)
		else:
			i += 1
	_liquid_layer.visible = false                          # tile_layer_delete (:210)
	queue_redraw()


## The recede driver (update:294-313), verbatim per active fall:
## narrow phase (cur_w > 2): every 8th frame (counter1&7 == 0) width -2,
## cur_xl = xl + ((w - cur_w) >> 1) (symmetric shrink toward center);
## sink phase: cur_yt += 1 + (counter1&1), cur_h = h - (cur_yt - yt),
## Active = false only when cur_h == EXACTLY 0 (:309).
func _ver4_recede() -> void:
	for wf in water:
		if not wf.active:
			continue
		if int(wf.cur_w) > 2:
			if (GameObj.gcounter1 & 7) == 0:
				wf.cur_w = int(wf.cur_w) - 2
				wf.cur_xl = int(wf.xl) + ((int(wf.w) - int(wf.cur_w)) >> 1)
		else:
			wf.cur_yt = int(wf.cur_yt) + 1 + (GameObj.gcounter1 & 1)
			wf.cur_h = int(wf.h) - (int(wf.cur_yt) - int(wf.yt))
			if int(wf.cur_h) == 0:
				wf.active = false


## Pre-render the two stamp textures (GM caches surfaces, draw:40-97):
## the 16x8 lip strip = tile TSRC1+$2 = $F2 stamped twice (draw:48-58), and a
## per-fall (clms<<3) x ((rows+1)<<3) body of tile TSRC2 = $F8 stamped with
## random +-1 flips (draw:82-92 choose(1,-1)). ts_Natural_1a_WRB atlas: byte
## tsrc -> col = low nibble, row = high nibble ($F2 -> (2,15), $F8 -> (8,15)).
func _ensure_ver4_textures() -> void:
	var need_body := false
	for wf in water:
		if wf.tex == null:
			need_body = true
	if _lip_tex != null and not need_body:
		return
	var tex: Texture2D = load("res://assets/tilesets/ts_Natural_1a_WRB.png")
	if tex == null:
		return
	var atlas := tex.get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var lip_src := WATER_TSRC1 + 0x2                        # draw:55
	var lip_rect := Rect2i((lip_src & 15) << 3, (lip_src >> 4) << 3, 8, 8)
	if _lip_tex == null:
		var lip := Image.create(16, 8, false, Image.FORMAT_RGBA8)
		lip.blit_rect(atlas, lip_rect, Vector2i(0, 0))
		lip.blit_rect(atlas, lip_rect, Vector2i(8, 0))
		_lip_tex = ImageTexture.create_from_image(lip)
	var body_rect := Rect2i((WATER_TSRC2 & 15) << 3, (WATER_TSRC2 >> 4) << 3, 8, 8)
	for wf in water:
		if wf.tex != null:
			continue
		var bw: int = int(wf.clms) << 3
		var bh: int = (int(wf.rows) + 1) << 3               # +1 row (draw:78)
		var img := Image.create(bw, bh, false, Image.FORMAT_RGBA8)
		for ci in bw >> 3:
			for cj in bh >> 3:
				var stamp := Image.create(8, 8, false, Image.FORMAT_RGBA8)
				stamp.blit_rect(atlas, body_rect, Vector2i(0, 0))
				if GmEngineRng.choose([1, -1]) < 0:         # x
					stamp.flip_x()
				if GmEngineRng.choose([1, -1]) < 0:         # y
					stamp.flip_y()
				img.blit_rect(stamp, Rect2i(0, 0, 8, 8), Vector2i(ci << 3, cj << 3))
		wf.tex = ImageTexture.create_from_image(img)


## Challenge_SwitchB_draw.gml case 4 (:6-155): per active fall — the shimmering
## lip row across the CURRENT width at cur_yt+YOFF0 (xoff = 3*sign(counter1&4)
## + ((cur_xl-xl)&7), height 8-(YOFF2-1) = 7), then the body surface cropped to
## the current rect ((surf_w-w)>>1, YOFF1 = 8-(counter1&7) v-scroll = 1 px/f)
## drawn at (cur_xl, cur_yt+YOFF0+YOFF2).
func _draw_ver4() -> void:
	var any := false
	for wf in water:
		if wf.active:
			any = true
	if not any:
		return
	_ensure_ver4_textures()
	if _lip_tex == null:
		return
	var xoff0 := 3 * (1 if (GameObj.gcounter1 & 4) != 0 else 0)     # draw:28
	var yoff0 := 3                                          # draw:30
	var yoff1 := 8 - (GameObj.gcounter1 & 7)                # draw:31
	var yoff2 := 2                                          # draw:32
	var ox := int(position.x)
	var oy := int(position.y)
	for wf in water:
		if not wf.active or wf.tex == null:
			continue
		var w: int = int(wf.cur_w)
		var h: int = int(wf.cur_h)
		var cur_xl: int = int(wf.cur_xl)
		var yt1: int = int(wf.cur_yt) + yoff0
		# lip strip (draw:124-131)
		var xoff: int = xoff0 + ((cur_xl - int(wf.xl)) & 7)
		var count := (w >> 3) + (1 if (w & 7) != 0 else 0)
		for j in count:
			var x := cur_xl + (j << 3)
			var lw := mini(mini((cur_xl + w) - x, 8), _lip_tex.get_width() - xoff)
			if lw > 0:
				draw_texture_rect_region(_lip_tex, Rect2(x - ox, yt1 - oy, lw, 7),
					Rect2(xoff, 0, lw, 7))
		# body (draw:148), cropped to the current rect + the YOFF1 v-scroll
		var surf_w: int = (wf.tex as Texture2D).get_width()
		var surf_h: int = (wf.tex as Texture2D).get_height()
		var sx := (surf_w - w) >> 1
		var bh := mini(h, surf_h - yoff1)
		if w > 0 and bh > 0:
			draw_texture_rect_region(wf.tex as Texture2D,
				Rect2(cur_xl - ox, yt1 + yoff2 - oy, w, bh),
				Rect2(sx, yoff1, w, bh))
