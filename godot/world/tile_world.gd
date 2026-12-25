class_name TileWorld
extends Node2D
## Owns a scene's collision + hazard grids and every tile MUTATION
## (migration step 3 — moved verbatim from main.gd). Grids are shared
## by reference with every actor (Godot 4 packed arrays; pinned by
## probe_services), so a smash here is seen by all readers.
## GM model: GM_ARCHITECTURE.md §2 (grids) and §5 (the SCS strike scan).

var solid: PackedInt32Array
var break_tiles: PackedInt32Array
var liquid: PackedInt32Array
var spike: PackedInt32Array
var w := 0
var h := 0

# --- BurnableMgr: FIRE-spell burnable bushes (obj 265; R7_BURNABLES_PLAN) ----
## burn = GM dg_RmTile_Burnable low byte per cell: 1 core (adds solid),
## 2 core-over-authored-solid (art burns, collision stays), 3 decoration.
## Populated by SceneLoader for the 8 BURNABLE rooms; empty elsewhere.
var burn: PackedInt32Array
## g.dg_anim_liquid: [layer, mask of g.counter1, DIR_ bits, x step, y step] of each layer that
## moves; a tile's width and back.
var liquids: Array = []
var scene_anims: Array = []      # dl_scene_anims: the room's tilesets with moving pictures
var chain := {}                  # global.dg_chain: cells of the CHAIN01/02 layers
var burn_layers: Array = []      # the BURNABLE TileMapLayer nodes (art erase)
## live fires = GM dg_Burnable rows: typ (col0), cnt (col2, 176±16 down to 0),
## spread (col3 delay), fx/fy (col5/6 jittered cell centre), big (col7 pick)
var _fires: Array = []
var _flames: BurnFlames = null

const BURN_DUR1 := 176           # BurnableMgr_Create.gml:6
const BURN_DUR2 := 16            # :7
const BURN_DUR3 := 32            # :8 min(32+16, 176-16) - 16
const BURN_SMALL_CUE := 32       # :10 SMALL_SPR_CUE


# --- light-gated HIDDEN tile layers (dark rooms Phase 2) ---------------------
## GM: tiles on "HIDDEN_xx" layers register a hide mask (scene_enter_add_tiles
## :425-435 -> tile_hidden_update_1a); on every rm_brightness CHANGE,
## update_rm_brightness:30-32 re-applies visibility via tile_hidden_update_2a ->
## tile_visibility.gml: lit (brightness >= 1) hides bit2, dark (0) hides bit1.
## All 138 authored layers use hide 01 — invisible until ANY light (candle or a
## lit torch). Solidity does NOT flip: HIDDEN layers are drawn layers; the
## SOLIDS grid is separate (a hidden-in-dark block still collides, as in GM).
## Port: SceneLoader stamps meta "hide_val" on the layer; this node polls the
## Main rm_brightness each frame and flips layer visibility on change (the
## GM change-hook, without touching main.gd).
var _hidden_applied := -999      # last brightness applied (-999 = never)


func _process(_dt: float) -> void:
	var b := _live_brightness()
	if b != -999:
		apply_hidden_tiles(b)


## The Main node's current rm_brightness (0 dark .. 2 full lit), or -999 when
## the scene isn't parented under Main yet (probes / bare scenes).
func _live_brightness() -> int:
	var scene := get_parent()
	if scene == null:
		return -999
	var mn := scene.get_parent()
	if mn == null:
		return -999
	var b = mn.get("rm_brightness")
	return int(b) if b != null else -999


## Initialize a freshly-created hide-gated layer's visibility to the CURRENT
## brightness. apply_hidden_tiles's change-guard only re-applies on a brightness
## CHANGE, so a layer added after the room's brightness already settled would
## otherwise stay wrong until the next change. Used for the Tyell disguise
## (Tyell_init2:65,71 author the tile HIDDEN=1) and its crumble.
func register_hidden_layer(layer: TileMapLayer) -> void:
	if layer == null or not layer.has_meta("hide_val"):
		return
	var b := _live_brightness()
	if b == -999:
		b = 2                              # no Main (probe): treat as fully lit
	layer.visible = tile_visibility(int(layer.get_meta("hide_val")), b)


## Re-apply hidden-layer visibility for `brightness` (tile_hidden_update_2a);
## no-op unless it changed since the last apply.
func apply_hidden_tiles(brightness: int) -> void:
	if brightness == _hidden_applied:
		return
	_hidden_applied = brightness
	var root := get_parent()
	if root == null:
		return
	for c in root.get_children():
		if c is TileMapLayer and c.has_meta("hide_val"):
			c.visible = tile_visibility(int(c.get_meta("hide_val")), brightness)


## gml_Script_tile_visibility.gml, verbatim: rm_brightness >= 1 -> visible
## unless hide bit2; else (full dark) visible unless hide bit1.
static func tile_visibility(hide: int, brightness: int) -> bool:
	if brightness >= 1:
		return (hide & 2) == 0
	return (hide & 1) == 0


## Solid type at a pixel (GM collide_solid_grid): 0 air / 1 solid / 2 one-way.
func solid_at(px: int, py: int) -> int:
	if px >= 0 and py >= 0 and (px >> 3) < w and (py >> 3) < h:
		return solid[(py >> 3) * w + (px >> 3)]
	return 0


## find_rc_solid.gml (whole script) over a solid grid `sol` (w x h cells, the
## GM dg_solid). Walks from (clm, row) by (dc, dr) (each sign()ed) for at most
## `count` cells (min(|count|, 255); 0 -> 255). Each step: stop if outside the
## CAMERA grid (is_in_grid against [cam_xl_min>>3, min(w, cam_xr_max>>3)) x
## [cam_yt_min>>3, min(h, cam_yb_max>>3)) — GmView must hold this room);
## return (row<<8)|clm when `cell & bits` (bits &= 15), or when bits == 0 and
## the RAW cell is 0 (the non-solid search); a (0,0) step stops after one test.
## Miss -> dflt (& $FFFF when given; GM -1 when omitted).
static func find_rc_solid(sol: PackedInt32Array, w_: int, h_: int, bits: int,
		clm: int, row: int, dc: int, dr: int, count := 255, dflt := -1) -> int:
	bits &= 15
	dc = signi(dc)
	dr = signi(dr)
	var n := mini(absi(count), 255)
	if n == 0:
		n = 255
	var min_x := maxi(0, GmView.cam_xl_min() >> 3)
	var min_y := maxi(0, GmView.cam_yt_min() >> 3)
	var grid_w := mini(w_, GmView.cam_xr_max() >> 3) - min_x
	var grid_h := mini(h_, GmView.cam_yb_max() >> 3) - min_y
	for _i in n:
		var gx := clm - min_x
		var gy := row - min_y
		if not (gx >= 0 and gy >= 0 and gx < grid_w and gy < grid_h):
			break
		var v := 0
		if clm < w_ and row < h_ and not sol.is_empty():
			v = sol[row * w_ + clm]
		if v & bits:
			return (row << 8) | clm
		if bits == 0 and v == 0:
			return (row << 8) | clm
		if dc == 0 and dr == 0:
			break
		clm += dc
		row += dr
	return dflt


## find_clm_solid.gml: horizontal find_rc_solid; default (row<<8)|(dflt_clm&255)
## when given (else -1); the result is `& 255` (so a bare miss returns 255).
static func find_clm_solid(sol: PackedInt32Array, w_: int, h_: int, bits: int,
		clm: int, row: int, dc: int, count := 255, dflt_clm := -1) -> int:
	var lim := mini(absi(count), 255)
	if lim == 0:
		lim = 255
	var d := -1
	if dflt_clm != -1:
		d = (row << 8) | (dflt_clm & 255)
	return find_rc_solid(sol, w_, h_, bits & 15, clm, row, dc, 0, lim, d & 0xFFFF if d != -1 else -1) & 255


## find_row_solid.gml: vertical find_rc_solid; default (dflt_row<<8)|(clm&255)
## when given (else -1); the result is `(r >> 8) & 255`.
static func find_row_solid(sol: PackedInt32Array, w_: int, h_: int, bits: int,
		clm: int, row: int, dr: int, count := 255, dflt_row := -1) -> int:
	var lim := mini(absi(count), 255)
	if lim == 0:
		lim = 255
	var d := -1
	if dflt_row != -1:
		d = (dflt_row << 8) | (clm & 255)
	return (find_rc_solid(sol, w_, h_, bits & 15, clm, row, 0, dr, lim, d & 0xFFFF if d != -1 else -1) >> 8) & 255


## Set/clear a solid CELL (GM tile_change_1a solidity write — the ArenaGate's
## closing columns). Shared-buffer semantics make it visible to every actor.
func set_solid_cell(cx: int, cy: int, on: bool) -> void:
	if cx >= 0 and cy >= 0 and cx < w and cy < h:
		solid[cy * w + cx] = 1 if on else 0


# --- runtime tile-art writes (GM tile_change_1a with a tile source) ----------
## Dynamically-written tiles (a FallingBlock landing into masonry, a Kakusu005
## floor row) go on one lazily-created layer under the Scene root, so
## smash_block's erase sweep (which walks every TileMapLayer sibling) removes a
## cell when the block is later re-broken. z 40 = above the room BG tile layers
## (z 1..~20), below sprites (z 45-50) — GM LAND_DEPTH 128 is a near-BG slot.
var _runtime_layer: TileMapLayer


func _ensure_runtime_layer() -> TileMapLayer:
	if _runtime_layer != null and is_instance_valid(_runtime_layer):
		return _runtime_layer
	var tml := TileMapLayer.new()
	tml.tile_set = TileDB.scene_set
	tml.name = "L_RUNTIME_TILES"
	tml.z_index = RenderLayers.RUNTIME_TILE
	var root := get_parent()
	if root != null:
		# match the room masonry palette (FallingBlock draws under PI_BGR1)
		var m = root.get_meta("bgr1_material") if root.has_meta("bgr1_material") else null
		if m != null:
			tml.material = m
		root.add_child(tml)
	_runtime_layer = tml
	return tml


# --- per-palette crumble layers (C2.1: a Tyell disguise brick crumbles at ITS
# palette) -------------------------------------------------------------------
## GM redraws a broken block's crumble at the brick's OWN depth: break_block.gml
## copies _DEPTH = dl_TILE_DEPTHS[dg_RmTile_Break>>8] into the anim slot and
## tile_anim_change_frame.gml:20-23,39 draws each frame (authored _depth = -1)
## at that depth. The port's break grid only holds the low byte, so instead we
## key off enemy_tyell.gd's L_TYELL_<pal> sibling layer: crumbles for a cell
## whose art lived there play on a per-material layer, not the shared bgr1
## runtime layer. hide_val=1 mirrors the crumble frames' HIDDEN=1
## (tile_data_init:425), so a dark-room crumble hides like the disguise did.
var _anim_pal_layers: Dictionary = {}      # Material -> TileMapLayer


func _ensure_anim_pal_layer(mat: Material) -> TileMapLayer:
	if _anim_pal_layers.has(mat):
		var l = _anim_pal_layers[mat]
		if is_instance_valid(l):
			return l
	var tml := TileMapLayer.new()
	tml.tile_set = TileDB.scene_set
	tml.name = "L_ANIM_PAL_%d" % _anim_pal_layers.size()
	tml.z_index = RenderLayers.RUNTIME_TILE
	tml.material = mat
	tml.set_meta("hide_val", 1)
	var root := get_parent()
	if root != null:
		root.add_child(tml)
	register_hidden_layer(tml)
	_anim_pal_layers[mat] = tml
	return tml


func _erase_anim_pal_cell(mat: Material, cx: int, cy: int) -> void:
	if _anim_pal_layers.has(mat):
		var l = _anim_pal_layers[mat]
		if is_instance_valid(l):
			l.erase_cell(Vector2i(cx, cy))


## The material of the per-palette sibling layer (enemy_tyell.gd L_TYELL_<pal>)
## whose art occupies this smashed block, or null when the art was on the shared
## bgr1 runtime layer (FallingBlocks / non-Tyell breakables). Every Tyell now
## relocates (even BGR1 -> L_TYELL_BGR1), so a Tyell brick returns its own
## palette material and its crumble matches (PalcG BGR1 -> bgr1, bit-identical).
## Scan the 2x2 so alignment quirks still resolve. MUST be read BEFORE the erase
## sweep in smash_block clears the cells.
func _pal_layer_material_at(cx: int, cy: int) -> Material:
	var root := get_parent()
	if root == null:
		return null
	for layer in root.get_children():
		if not (layer is TileMapLayer) or layer == _runtime_layer:
			continue
		if not String(layer.name).begins_with("L_TYELL_"):
			continue
		for o in ANIM_ORIGIN:
			if layer.get_cell_source_id(Vector2i(cx + o.x, cy + o.y)) != -1:
				return layer.material
	return null


## GM tile_change_1a for a RUNTIME write: set the solid + break-code grids and
## paint the art tile. `bg_name` = GM background name (ts_Man_made_1a_WRB for
## falling blocks); `tsrc` low nibble = atlas col, high nibble = atlas row.
## `solid_v` < 0 leaves the collision cell alone; `unique` low byte in
## {160,163,168,171} writes the break-tile code so the tile is re-breakable.
func write_tile(px: int, py: int, bg_name: String, tsrc: int, solid_v: int, unique: int) -> void:
	var cx := px >> 3
	var cy := py >> 3
	if cx < 0 or cy < 0 or cx >= w or cy >= h:
		return
	var i := cy * w + cx
	if solid_v >= 0:
		solid[i] = solid_v
	var code := unique & 255
	if code == 160 or code == 163 or code == 168 or code == 171:
		break_tiles[i] = code
	var r: Array = TileDB.resolve(bg_name, false)
	if int(r[0]) >= 0:
		var cols: int = int(r[1])
		var col := tsrc & 15
		var row := (tsrc >> 4) & 15
		# tsrc atlas coords are absolute in the source sheet; clamp defensively
		if col < cols:
			_ensure_runtime_layer().set_cell(Vector2i(cx, cy), int(r[0]), Vector2i(col, row))


# --- dg_tile_anim: crumble / regen sequences (tile_data_init.gml:101-416) ----
## Each frame is [cue, [tsrc TL,TR,BL,BR], solid, break_code] plus an optional
## 5th element naming the frame's TILESET (default ANIM_BG) — the BREAK__03
## block (168) authors its brick frames in ts_Man_made_7a_WRB but its dust in
## 1a (tile_data_init.gml:825-1045 flips `_dl_ts` per frame). tsrc byte =
## atlas (col = byte&15, row = byte>>4); 0 = empty (erase).
## The 2x2 lays out at rc offsets [(0,0),(1,0),(0,1),(1,1)]. Break_code is the
## crumble id on frame 0, then 0 so it can't re-trigger. loop=true reverses at
## the end (171 regrows). The intact block stays SOLID until cue 33 — that slow
## drop is the fidelity fix (the old path vanished the whole 2x2 in 18 frames).
const ANIM_BG := "ts_Man_made_1a_WRB"
const ANIM_ORIGIN := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
const ANIM_SEQ := {
	163: {   # crumble bridge, one-shot, ~49 frames
		"loop": false,
		"frames": [
			[1,  [0x49, 0x4A, 0x59, 0x5A], 1, 163],
			[2,  [0x49, 0x4A, 0x59, 0x5A], 1, 0],
			[8,  [0x4B, 0x4B, 0x5B, 0x5B], 1, 0],
			[24, [0x4F, 0x4F, 0x5F, 0x5F], 1, 0],
			[33, [0x4F, 0x4F, 0x5F, 0x5F], 0, 0],
			[40, [0, 0, 0, 0], 0, 0],
			[49, [0, 0, 0, 0], 0, 0],
		],
	},
	171: {   # regenerating crumble (CRUMBLE_FLOOR_REGEN_VER 2), ~104f then regrows
		"loop": true,
		"frames": [
			[1,   [0x4C, 0x4D, 0x5C, 0x5D], 1, 171],
			[2,   [0x4C, 0x4D, 0x5C, 0x5D], 1, 0],
			[8,   [0x4E, 0x4E, 0x5E, 0x5E], 1, 0],
			[24,  [0x2E, 0x2E, 0x3E, 0x3E], 1, 0],
			[33,  [0x2E, 0x2E, 0x3E, 0x3E], 0, 0],
			[40,  [0x2F, 0x2F, 0x3F, 0x3F], 0, 0],
			[104, [0x2F, 0x2F, 0x3F, 0x3F], 0, 0],
		],
	},
	160: {   # TID_BREAK1 sword/glove-broken block (break_block.gml + tile_data_init
	         # :672-799). GM seeds the anim at frame index 1 (SKIPPING the intact
	         # frame) and clears the 2x2 solidity immediately, so we open on the
	         # CRACKED frame, non-solid. Cues 2->10->18 in GM (~8f crack, ~8f dust).
		"loop": false,
		"frames": [
			[1,  [0x94, 0x95, 0x96, 0x97], 0, 0],   # TSRC_BREAK1_B  cracked
			[9,  [0x9C, 0x9C, 0x9D, 0x9D], 0, 0],   # TSRC_BREAK1_C  dust
			[17, [0, 0, 0, 0], 0, 0],               # empty
			[18, [0, 0, 0, 0], 0, 0],               # end -> freed
		],
	},
	168: {   # TID_BREAK3 ($A8) REGENERATING block (tile_data_init.gml:825-1045;
	         # rooms EastA_138 + TownA_111). break_block.gml handles 160 and 168
	         # identically: seed at frame num 1 (the CRACKED frame, cue 2) with
	         # the 2x2 solid+break cleared at once. Cue arithmetic verbatim:
	         # 1 /+1 2 /+8 10 /+8 18 /+$80 146 (the "About 2 seconds" regen
	         # delay) /+8 154 /+5 159 /+1 160. Frame 7 (cue 159) RESTORES
	         # TID_SOLID1 + the 168 break code — the block regrows re-breakable.
	         # Brick frames = ts_Man_made_7a_WRB (TSRC_BREAK3_A 82 83 92 93 /
	         # _B 86 87 96 97); dust = 1a TSRC_BREAK1_C (4F 4F 5F 5F). One-shot
	         # forward (GM regen is forward frames, not the 171-style reverse);
	         # the slot frees with the intact art + grids in place.
		"loop": false,
		"frames": [
			[2,   [0x86, 0x87, 0x96, 0x97], 0, 0, "ts_Man_made_7a_WRB"],
			[10,  [0x4F, 0x4F, 0x5F, 0x5F], 0, 0],
			[18,  [0, 0, 0, 0], 0, 0],
			[146, [0x4F, 0x4F, 0x5F, 0x5F], 0, 0],
			[154, [0x86, 0x87, 0x96, 0x97], 0, 0, "ts_Man_made_7a_WRB"],
			[159, [0x82, 0x83, 0x92, 0x93], 1, 168, "ts_Man_made_7a_WRB"],
			[160, [0x82, 0x83, 0x92, 0x93], 1, 168, "ts_Man_made_7a_WRB"],
		],
	},
}

## live slots: {code, clm, row, counter, fi, dir}
var _anims: Array = []


## Seed a crumble/break animation at the 2x2 block ORIGIN (clm, row). Erases the
## original bridge art so only the animated frames show; plays _BridgeCrumble.
func spawn_anim(code: int, clm: int, row: int, play_sound := true, mat: Material = null) -> void:
	if not ANIM_SEQ.has(code):
		return
	for a in _anims:
		if a.clm == clm and a.row == row:
			return                                  # already crumbling here
	for o in ANIM_ORIGIN:
		_erase_original_cell(clm + o.x, row + o.y)  # drop the static bridge tile
	# mat != null -> a relocated Tyell disguise: draw the crumble at its palette
	# (C2.1), not the shared bgr1 runtime layer.
	var slot := {"code": code, "clm": clm, "row": row, "counter": 0, "fi": 0, "dir": 1, "mat": mat}
	_anims.append(slot)
	_apply_anim_frame(slot)
	# crumble bridges self-narrate; smash_block already plays _BlockBreak, so it
	# seeds the break anim with play_sound=false to avoid a doubled cue.
	if play_sound and Svc.audio != null:
		Svc.audio.play("_BridgeCrumble")


## update_tile_anims: advance every live slot one frame (counter ±1), applying
## the next/previous frame as it crosses a cue. One-shots free at the end;
## loopers (171) reverse and regrow, then free once intact again.
func tick_anims() -> void:
	for a in _anims.duplicate():
		_tick_one_anim(a)
	for q in liquids:                                # :87-122
		if GameObj.gcounter1 & q[1] or not is_instance_valid(q[0]):
			continue
		for axis in 2:
			var d: int = q[2] & (3 if axis == 0 else 12)
			if d == 0:
				continue
			q[3 + axis] = (q[3 + axis] + 1) & 7
			q[0].position[axis] += (1 if d & 5 else -1) * (1 if q[3 + axis] else -7)
	for n in scene_anims:                            # :159-187
		if GameObj.gcounter1 % 8 == 0:
			TileDB.assign(n, (GameObj.gcounter1 >> 3) % (TileDB.LIVE[n] as Array).size())


func _tick_one_anim(a: Dictionary) -> void:
	var seq: Dictionary = ANIM_SEQ[a.code]
	var frames: Array = seq.frames
	a.counter += a.dir
	if a.dir > 0:
		var ni: int = a.fi + 1
		if ni < frames.size() and a.counter >= int(frames[ni][0]):
			a.fi = ni
			_apply_anim_frame(a)
			if a.fi == frames.size() - 1:
				if seq.loop:
					a.dir = -1                       # regrow (171)
				else:
					_anims.erase(a)                  # gone for good (163)
	else:
		var pi: int = a.fi - 1
		if pi >= 0 and a.counter <= int(frames[a.fi][0]):
			a.fi = pi
			_apply_anim_frame(a)
			if a.fi == 0:
				_anims.erase(a)                      # fully regrown


func _apply_anim_frame(a: Dictionary) -> void:
	var f: Array = ANIM_SEQ[a.code].frames[a.fi]
	var tsrc4: Array = f[1]
	var solid_v: int = f[2]
	var code: int = f[3]
	var mat = a.get("mat", null)          # non-null -> Tyell crumble at its palette
	for i in 4:
		var cx: int = a.clm + ANIM_ORIGIN[i].x
		var cy: int = a.row + ANIM_ORIGIN[i].y
		if cx < 0 or cy < 0 or cx >= w or cy >= h:
			continue
		var idx := cy * w + cx
		solid[idx] = solid_v
		break_tiles[idx] = code
		var ts: int = tsrc4[i]
		if ts == 0:
			if mat != null:
				_erase_anim_pal_cell(mat, cx, cy)
			else:
				_erase_runtime_cell(cx, cy)
		else:
			# per-frame tileset (element 5, default ANIM_BG): 168's 7a<->1a swap
			var bg: String = str(f[4]) if f.size() > 4 else ANIM_BG
			var r: Array = TileDB.resolve(bg, false)
			if int(r[0]) >= 0 and (ts & 15) < int(r[1]):
				var lyr: TileMapLayer = _ensure_anim_pal_layer(mat) if mat != null \
					else _ensure_runtime_layer()
				lyr.set_cell(Vector2i(cx, cy), int(r[0]), Vector2i(ts & 15, ts >> 4))


## Erase a cell from the room's ORIGINAL tile layers (not the runtime layer).
func _erase_original_cell(cx: int, cy: int) -> void:
	var root := get_parent()
	if root == null:
		return
	for layer in root.get_children():
		if layer is TileMapLayer and layer != _runtime_layer:
			layer.erase_cell(Vector2i(cx, cy))


func _erase_runtime_cell(cx: int, cy: int) -> void:
	if _runtime_layer != null and is_instance_valid(_runtime_layer):
		_runtime_layer.erase_cell(Vector2i(cx, cy))


## Sword strikes + stand-on crumble, once per frame (GM PC_update_2b +
## PC_update_1c). Probes the SCS tip point (plus one 8px closer on horizontal
## stabs); the first point inside solid type 1 is the strike. Breakables
## smash as aligned 2x2 blocks; plain solid clanks; horizontal stabs recoil.
func tick_break(player: Player) -> void:
	# BurnableMgr_update slot (g_Step_A2:50 -- after update_pc_proj, before
	# update_tile_anims): PC-flame ignition + the burn/spread tick.
	if not burn.is_empty() or not _fires.is_empty():
		var fls: Array = get_tree().get_nodes_in_group("player_flames") \
			if is_inside_tree() else []
		tick_burnables(fls)
	if break_tiles.is_empty() or player == null:
		return
	var sp := player.sword_scan_point()
	if sp.x >= 0:
		var horiz := (player.attack_bits() & 3) != 0
		var pts: Array[Vector2i] = [sp]
		if horiz:
			pts.append(Vector2i(sp.x - 8 * player.x_scale, sp.y))
		var hit := Vector2i(-1, -1)
		for p in pts:
			var cx := p.x >> 3
			var cy := p.y >> 3
			if cx >= 0 and cy >= 0 and cx < w and cy < h \
					and solid[cy * w + cx] == 1:
				hit = Vector2i(cx, cy)
				break
			if horiz and (player.collide_solid_inst(p.x, p.y) != null or _in_ganon1(p)):   # :65-75
				if Svc.audio != null:
					Svc.audio.play("_StrikeSolid")
				player.control1_timer = 24
				player.hspd = (12 * -player.x_scale) & 255
				break
		if hit.x >= 0:
			var v := break_tiles[hit.y * w + hit.x] & 255
			# GM PC_update_2b:85 gates the break behind the GLOVE (f.items & 2);
			# without it a breakable block acts like any solid wall (clank).
			if (v == 160 or v == 168) and (Player.items & 2) \
					and (not player.is_cucco or (Player.cucco_skills & 4)):   # BREAK1
				var a := align_block(hit.x, hit.y, 160, 168)
				smash_block(a.x, a.y)
				if not horiz:
					player.vspd = 0            # thrust through a block: no pogo
			elif horiz:
				if Svc.audio != null:
					Svc.audio.play("_StrikeSolid")
			if horiz:                          # clank recoil (Pushback_DURATION)
				player.control1_timer = 24
				player.hspd = (12 * -player.x_scale) & 255
	tick_anims()


func _in_ganon1(p: Vector2i) -> bool:
	var g: GameObj = GameObj.ganon1
	if not GameObj._inst_live(g):
		return false
	var d := GameObj.gm_dims(g)
	return GameObj.point_in_rect(p.x, p.y, g.xl, g.yt, d.x, d.y)


## PC_update_1c.gml:71-151 (mod_CRUMBLE_TILES ships 1): a bridge or floor of tiles 163 /
## 171 gives way under either of his feet, the left one first. The ~49 frame (163) / ~104
## frame regrowing (171) animation does the rest.
func tick_crumble(player: Player) -> void:
	if break_tiles.is_empty() or player == null:
		return
	for off in player.cs_btm:
		var fx: int = (player.xl + off.x) >> 3
		var fy: int = (player.yt + off.y) >> 3
		if fx < 0 or fy < 0 or fx >= w or fy >= h:
			continue
		var fv := break_tiles[fy * w + fx] & 255
		if fv == 163 or fv == 171:
			var at := align_block(fx, fy, 163, 171)
			spawn_anim(fv, at.x, at.y)
			return


## GM break_block callers align the struck cell to its block's TOP-LEFT first
## (PC_update_2b sword over ids 160/168, PC_update_1c crumble over 163/171):
## walk left/up through the contiguous run of that id pair; a cell an odd
## offset from the run edge steps back one (blocks are 2x2 from the run edge).
func align_block(cx: int, cy: int, id_a: int, id_b: int) -> Vector2i:
	var c2 := cx
	while c2 - 1 >= 0:
		var v := break_tiles[cy * w + (c2 - 1)] & 255
		if v != id_a and v != id_b:
			break
		c2 -= 1
	if (cx & 1) != (c2 & 1):
		cx -= 1
	var r2 := cy
	while r2 - 1 >= 0:
		var v2 := break_tiles[(r2 - 1) * w + cx] & 255
		if v2 != id_a and v2 != id_b:
			break
		r2 -= 1
	if (cy & 1) != (r2 & 1):
		cy -= 1
	return Vector2i(cx, cy)


## Clear a 2x2 block from the collision + break grids and erase its art; poof.
func smash_block(cx: int, cy: int) -> void:
	# capture the block's break code BEFORE clearing: break_block.gml:25 writes
	# `dg_RmTile_Break[#CLM,ROW] & $FF` (160 or 168) into the anim slot.
	var code := 160
	if cx >= 0 and cy >= 0 and cx < w and cy < h \
			and (break_tiles[cy * w + cx] & 255) == 168:
		code = 168
	# C2.1: capture the disguise brick's own palette (its L_TYELL_<pal> sibling)
	# BEFORE the erase sweep clears it, so the crumble plays at that palette
	# (GM: break_block inherits the brick's _DEPTH). Null = bgr1 runtime art
	# (FallingBlocks / non-Tyell breakables) -> crumble stays bgr1, unchanged.
	var pal_mat := _pal_layer_material_at(cx, cy)
	for j in 4:
		var bx := cx + (j & 1)
		var by := cy + (1 if j > 1 else 0)
		if bx < 0 or by < 0 or bx >= w or by >= h:
			continue
		var i := by * w + bx
		solid[i] = 0
		break_tiles[i] = 0
		if get_parent() != null:
			for layer in get_parent().get_children():
				if layer is TileMapLayer:
					layer.erase_cell(Vector2i(bx, by))
	if Svc.audio != null:
		Svc.audio.play("_BlockBreak")
	# GM break_block seeds a dg_tile_anim (TID_BREAK1/TID_BREAK3): cracked ->
	# dust -> gone, NOT a flame. The old Torch "poof" read as a lit candle at
	# the smash site. spawn_anim draws the crack/dust on the runtime layer over
	# the now-cleared 2x2; silent because _BlockBreak already fired. A 168
	# block plays its REGENERATING sequence — solid + break code return at cue
	# 159, so it can be smashed again (tile_data_init.gml:825-1045).
	# (Gate = "has a scene parent", not is_inside_tree — spawn_anim is fully
	# null-guarded and probes drive TileWorld during SceneTree._init, where
	# add_child'ed nodes are not yet in-tree.)
	if get_parent() != null:
		spawn_anim(code, cx, cy, false, pal_mat)
	if Svc.events != null:
		Svc.events.block_broken.emit(Vector2i(cx, cy))


# --- BurnableMgr runtime (BurnableMgr_update / _update_1a / _Draw) -----------

func burn_val(cx: int, cy: int) -> int:
	if cx >= 0 and cy >= 0 and cx < w and cy < h and not burn.is_empty():
		return burn[cy * w + cx]
	return 0


## sign_(irandom(1)) (sign_.gml): +1 on a 1 draw, else -1.
static func _sgn_irandom1() -> int:
	return 1 if GmEngineRng.irandom(1) == 1 else -1


## Light one burnable cell (BurnableMgr_update_1a): consumes the grid cell,
## seeds a fire row, pulses the crackle. `big` = the PC-flame ignition path
## (:13 passes 1 -> the big spr_Flame1 art is guaranteed).
func ignite(cx: int, cy: int, big := false) -> bool:
	var v := burn_val(cx, cy)
	if v == 0:
		return false
	burn[cy * w + cx] = 0
	# engine-RNG draws in GML order (BurnableMgr_update_1a.gml:21-28)
	var cnt := BURN_DUR1 + GmEngineRng.irandom(BURN_DUR2) * _sgn_irandom1()   # :21
	var spread := GmEngineRng.irandom(BURN_DUR3) + BURN_DUR2                  # :22
	var fx := (cx << 3) + 4 + GmEngineRng.irandom(1) * _sgn_irandom1()        # :25
	var fy := (cy << 3) + 4 + GmEngineRng.irandom(1) * _sgn_irandom1()        # :27
	var big_spr := GmEngineRng.irandom(3) == 0 or big   # :28 `!irandom(3) || BIG` (draw first)
	_fires.append({"typ": v, "cnt": cnt, "spread": spread, "fx": fx, "fy": fy,
		"big": big_spr})
	GameAudio.fire_request()      # BurnableMgr_update_1a.gml:36 aud_play_fire(1)
	_ensure_flames()
	return true


## One frame of the burn (BurnableMgr_update.gml:21-113), run from tick_break
## in GM step order (g_Step_A2:50, after the PC projectiles, before the tile
## anims). `flames` = the live PlayerFlame nodes (GM dl_goc2 BIT_FIR1 pass).
func tick_burnables(flames: Array) -> void:
	# PC FIRE ignition (:4-20): the flame's centre cell over grid val 1/2
	# lights it (big sprite) and the projectile dies (state = 0 -- no
	# disintegrate, matching the bubble-wake extinguish path)
	if not burn.is_empty():
		# newest first: BurnableMgr_update.gml:4 walks dl_goc2 from its end
		for fi in range(flames.size() - 1, -1, -1):
			var fl = flames[fi]
			if not is_instance_valid(fl) or fl.get("_spent"):
				continue
			var fcx := int((fl as Node2D).position.x) >> 3
			var fcy := int((fl as Node2D).position.y) >> 3
			var fv := burn_val(fcx, fcy)
			if (fv == 1 or fv == 2) and ignite(fcx, fcy, true):
				fl.extinguish()
	if _fires.is_empty():
		return
	# newest first (:41 `for(_i=_COUNT-1; _i>=0; _i--)`); fires lit during the
	# pass are appended past _COUNT and wait for the next frame
	var burning := _fires.duplicate()
	burning.reverse()
	for f in burning:
		if int(f.cnt) <= 0:
			# an EXTINGUISHED row (waterfall-zeroed): idles art-in-place in GM
			# (:44-48) -- dropping it is equivalent (cell already 0, no re-light)
			_fires.erase(f)
			continue
		f.cnt = int(f.cnt) - 1                                   # :51
		if int(f.cnt) == 0:
			_burn_out(f)                                         # :55-84
		# spread (:86-110) still runs on the burn-out frame -- cnt <= 16 makes
		# the last ignition sweep GUARANTEED, so a bush chain never strands
		if int(f.spread) > 0:
			f.spread = int(f.spread) - 1
		if int(f.spread) == 0:
			_spread_from(f)
		if int(f.cnt) == 0:
			_fires.erase(f)
	if _flames != null:
		_flames.queue_redraw()


## Natural burn-out (:55-84): delete the tile art; type 1 clears its added
## collision (_val 0), types 2/3 leave the solid grid (-1); then the 3x3
## sweep deletes any val-3 DECORATION neighbours instantly.
func _burn_out(f: Dictionary) -> void:
	var cx := int(f.fx) >> 3                     # jitter is +-1 inside the cell
	var cy := int(f.fy) >> 3
	_erase_burn_cell(cx, cy)
	if int(f.typ) == 1 and cx >= 0 and cy >= 0 and cx < w and cy < h:
		solid[cy * w + cx] = 0
	for jn in 9:
		if jn == 4:
			continue
		var nx := cx - 1 + (jn % 3)
		@warning_ignore("integer_division")
		var ny := cy - 1 + (jn / 3)
		if nx >= 0 and ny >= 0 and nx < w and ny < h \
				and (burn[ny * w + nx] & 255) == 3:
			_erase_burn_cell(nx, ny)
			burn[ny * w + nx] = 0


## Spread scan (:86-110): each 3x3 neighbour with grid val 1/2 ignites at 50%
## per frame (!irandom(1)), guaranteed once the fire is in its last 16 frames.
func _spread_from(f: Dictionary) -> void:
	var cx := int(f.fx) >> 3
	var cy := int(f.fy) >> 3
	for jn in 9:
		if jn == 4:
			continue
		var nx := cx - 1 + (jn % 3)
		@warning_ignore("integer_division")
		var ny := cy - 1 + (jn / 3)
		var v := burn_val(nx, ny)
		if v == 1 or v == 2:
			if int(f.cnt) <= 16 or GmEngineRng.irandom(1) == 0:   # BurnableMgr_update:104
				ignite(nx, ny)


## Challenge ver-4 waterfall coupling (Challenge_SwitchB_update.gml:184-220):
## fires inside an active fall's CURRENT rect are snuffed -- counter/spread
## zeroed, flame vanishes, the half-burned ART stays (no tile change) and the
## cell can never re-light (it was consumed at ignition).
func extinguish_in_rect(r: Rect2) -> void:
	for f in _fires:
		if int(f.cnt) > 0 and r.has_point(Vector2(int(f.fx), int(f.fy))):
			f.cnt = 0
			f.spread = 0


func _erase_burn_cell(cx: int, cy: int) -> void:
	for lyr in burn_layers:
		if is_instance_valid(lyr):
			(lyr as TileMapLayer).erase_cell(Vector2i(cx, cy))


func _ensure_flames() -> void:
	if _flames != null and is_instance_valid(_flames):
		return
	_flames = BurnFlames.new()
	_flames.tw = self
	# GM depth = the burnable tile's depth - 1 = one slot NEARER the viewer
	# (BurnableMgr_Draw:16); the BURNABLE layers are FG (z 60+), so +1 on top.
	var zt := 45
	for lyr in burn_layers:
		if is_instance_valid(lyr):
			zt = maxi(zt, (lyr as TileMapLayer).z_index + 1)
	_flames.z_index = zt
	add_child(_flames)


## The flame overlay (BurnableMgr_Draw): per live fire, the big art (col7:
## spr_Flame1/Flame2, centre-origin) while counter >= 32, else the small one;
## y lifted by (h-8)/2; x-flip = sign_(counter & 4) (flickers every 4f);
## palette PI_MOB_ORG (Create:14) via the mob-field ORG swap material.
class BurnFlames extends Node2D:
	var tw: TileWorld
	var _tex_f1: Texture2D
	var _tex_f2: Texture2D
	var _tex_small: Texture2D

	func _init() -> void:
		_tex_f1 = load("res://assets/enemies/spr_Flame1_0.png")
		_tex_f2 = load("res://assets/enemies/spr_Flame2_0.png")
		_tex_small = load("res://assets/enemies/spr_Flame_Small_1a_0.png")
		var cfg = Palette._config()
		var pal: Array = cfg.get("mob_field", {}).get("ORG", [])
		if not pal.is_empty():
			var from_arr := PackedColorArray([Color("#FFFFFF"), Color("#FF0000"),
				Color("#0000FF"), Color("#00FF00"),
				Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
			var to_arr := PackedColorArray()
			for c in pal:
				to_arr.append(Color(str(c)))
			while to_arr.size() < 8:
				to_arr.append(Color(0, 0, 0, 0))
			var mat := ShaderMaterial.new()
			mat.shader = Palette.swap_shader()
			mat.set_shader_parameter("c_from", from_arr)
			mat.set_shader_parameter("c_to", to_arr)
			material = mat

	func _draw() -> void:
		if tw == null:
			return
		for f in tw._fires:
			var cnt: int = int(f.cnt)
			if cnt <= 0:
				continue
			var tex: Texture2D = _tex_small
			if cnt >= TileWorld.BURN_SMALL_CUE:
				tex = _tex_f1 if f.big else _tex_f2
			if tex == null:
				continue
			var dx := float(int(f.fx)) - tex.get_width() * 0.5
			var dy := float(int(f.fy)) - ((tex.get_height() - 8) >> 1) \
				- tex.get_height() * 0.5
			if (cnt & 4) == 0:            # sign_(cnt & 4) = -1 -> mirrored
				draw_set_transform(Vector2(int(f.fx), 0), 0.0, Vector2(-1, 1))
				draw_texture(tex, Vector2(-tex.get_width() * 0.5, dy))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_texture(tex, Vector2(dx, dy))
