class_name BlockB
extends GameObj
## GM BlckB (obj 204, parent GOB2, sprite spr_Block_02a): a camouflaged SOLID
## block (PI_BGR2 spawn palette), no longer the old static approximation —
## BlockB_update.gml is a FALLING block:
##  - support removed (had cs&4, lost it) OR its `_ChainHang` chain released by
##    Challenge_BlockConfiguration ver 2 (Chain_connected 1→0 edge) → a 3-frame
##    fall delay (Fall_delay_DURATION, BlockB_init2.gml:72), then a real 4.4
##    gravity fall: vspd_grav 2, cap VSPD_MAX $50 (init2:62-64, update:62-64);
##  - at fall start (non-chain only) its 4 solid cells clear (update:33-47);
##    a CHAIN-hang block SKIPS that clear — Chain_hang stays true until landing
##    (update:36-37 `!Chain_hang` guard), so its hang-position cells remain
##    solid forever: a GM quirk, ported verbatim;
##  - while falling at vspd >= $10 its body damages the PC (update:90-98
##    GOB_body_collide_pc_body_1a + pc.yt+pc.hh >= yt+8 gate);
##  - landing (cs&4): re-solidify 4 cells at the rest position, vspd 0,
##    Chain_hang false, _BridgeCrumble (update:71-89);
##  - below cam_yb_max()+$18 → despawn (update:104-108).
## Chain state (BlockB_init2.gml:15-47): `_ChainHang` spawn extra + a ceiling
## found above (find_row_solid TID_SOLID1|TID_ONEWY1 upward from yt>>3) arm
## Chain_hang; the chain links draw from Chain_YT down while connected
## (BlockB_draw.gml:4-27, ts_Man_made_1a_WRB tiles $15/$16 halves at x-4).
## It is also a solid object (GameObj.solid_insts) with its body box: 16x16 at rest, row 1 while
## it falls.

const VSPD_MAX := 0x50            # BlockB_init2.gml:62
const VSPD_GRAV := 2              # BlockB_init2.gml:63
const FALL_DELAY := 3             # Fall_delay_DURATION (BlockB_init2.gml:72)
const BODY_HB_IDX1 := 0x01        # falling box (init2:67)
const BODY_HB_IDX2 := 0x66        # resting 16x16 box (init2:68)

# dg_CS_OFF row 11 "16x16 BlockB" (init_cs_points_data.gml:315-336).
const OFF_B := {
	"top": [Vector2i(3, -1), Vector2i(12, -1)], "btm": [Vector2i(3, 16), Vector2i(12, 16)],
	"rgt": [Vector2i(16, 3), Vector2i(16, 12)], "lft": [Vector2i(-1, 3), Vector2i(-1, 12)],
}

var ww := 16
var hh := 16
var chain_hang := false
var chain_connected := true
var _chain_connected_prev := true
var chain_yt := 0                 # ceiling row * 8 (Chain_YT)
var chain_count := 0              # ChainLink_COUNT (8px links)
var fall_delay := 0
var _booted := false
var _falling := false             # "falling_blocks" group membership latch
var _tex: Texture2D
var _chain_tex: Texture2D
var bgr_material: Material = null
var chain_material: Material = null   # Chain_PI = PI_BGR4
var _chain: Node2D = null
var _chain_extra := false             # the `_ChainHang` spawn extra


static func make(s := {}) -> BlockB:
	var b := BlockB.new()
	for e in s.get("extras", []):
		b._chain_extra = b._chain_extra or str(e).contains("_ChainHang")
	b._tex = load("res://assets/enemies/spr_Block_02a_0.png")
	if b._tex != null:
		b.ww = b._tex.get_width()
		b.hh = b._tex.get_height()
	b.cs_top = OFF_B.top
	b.cs_btm = OFF_B.btm
	b.cs_rgt = OFF_B.rgt
	b.cs_lft = OFF_B.lft
	b.vspd_grav = VSPD_GRAV
	b.body_hb_idx = BODY_HB_IDX2
	return b


func place_px(px: int, py: int) -> void:
	# BlockB_init2.gml:7 set_xlyt(round8(xl), round8(yt));
	# round8 = ((v>>3)<<3) + ((v&4)<<1) (round8.gml)
	xl = ((px >> 3) << 3) + ((px & 4) << 1)
	yt = ((py >> 3) << 3) + ((py & 4) << 1)
	position = Vector2(xl, yt)
	add_to_solid_insts(1)
	solid_box = Rect2i(body_box())     # GameObject_create: update_body_hb_1a
	# GM init2 runs at CREATE time (chain scan + footprint write) — boot now if
	# the grid is already wired (main sets .solid before place_px), so sibling
	# blocks see each other's cells on their first tick (the MazIs_156 stack).
	if not solid.is_empty():
		_boot()


## BlockB_init2: chain detection (BEFORE the footprint write — GM scans the
## room grid without the block's own cells), then the 2x2 solid write (:85-91).
func _boot() -> void:
	if _booted:
		return
	_booted = true
	if bgr_material != null:
		material = bgr_material
	# chain scan (init2:23-26): from the sprite-centre column (x = xl+8,
	# spr_Block_02a origin 8,8) upward from the block's own row, first cell with
	# TID_SOLID1|TID_ONEWY1; none found -> (cam_yt_min() div 8) - 1 = row -1.
	var scan_col := (xl + 8) >> 3
	var row := yt >> 3
	var found := -1
	while row >= 0:
		if scan_col >= 0 and scan_col < solid_w and row < solid_h \
				and (solid[row * solid_w + scan_col] & 3) != 0:
			found = row
			break
		row -= 1
	chain_yt = found * 8
	chain_count = maxi(0, (yt - chain_yt) >> 3)   # ChainLink_H = 8 (init2:21,26)
	chain_hang = _chain_extra and chain_count > 0      # init2:34-46
	chain_connected = true
	_chain_connected_prev = true
	_set_cells(1)                                 # tiles -> solid (init2:85-91)


## Write/clear the block's 4 solid cells (GM tile_change_1a(0, x, y, -1, 0, v):
## collision-grid only, no art — the block IS its own art).
func _set_cells(v: int) -> void:
	if solid.is_empty():
		return
	for i in 4:
		var cx := (xl + ((i & 1) << 3)) >> 3
		var cy := (yt + ((8 if i > 1 else 0))) >> 3
		if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
			solid[cy * solid_w + cx] = v


## "falling_blocks" group only WHILE falling: the port's Kakusu checks consume
## the group (kakusu.gd Kakusu014 loop / _is_crush_block), mirroring GM's
## `with(BlckB) if (vspd && body_collide)` crush (Kakusu_update.gml:90-101,
## Kakusu014_update.gml:10-21). No spawner interplay: the challenge destroys
## the Spawner_FallingBlock before the prize block ever falls.
func _falling_group(on: bool) -> void:
	if on == _falling:
		return
	_falling = on
	if not is_inside_tree():
		return
	if on:
		add_to_group("falling_blocks")
	else:
		remove_from_group("falling_blocks")


func tick(player: Player) -> void:
	if not _booted:
		_boot()
	# BlockB_update.gml, verbatim order:
	var cs4 := cs & 4                              # :4 (_CS4 before the rescan)
	update_cs_base(1)                              # :6 GO_update_cs
	if chain_hang:
		if _chain_connected_prev and not chain_connected:
			fall_delay = FALL_DELAY                # :8-15 chain released
	else:
		if cs4 != 0 and (cs & 4) == 0:
			fall_delay = FALL_DELAY                # :17-23 ground removed
	if fall_delay > 0:
		fall_delay -= 1
		if fall_delay == 0 and not chain_hang:
			# :33-47 fall start: tiles -> non-solid. A chain-hang block SKIPS
			# this (Chain_hang true until landing) — its hang cells STAY solid
			# (GM quirk, update:36-37; ported verbatim).
			_set_cells(0)
	body_hb_idx = BODY_HB_IDX2                     # :52
	if fall_delay == 0 and (cs & 4) == 0:
		if not chain_hang or not chain_connected:  # :58-59
			_falling_group(true)
			_update_y()                            # :61 updateY (4.4 + grav 2)
			if vspd < 0x80 and vspd > VSPD_MAX:    # :62-64 positive cap $50
				vspd = VSPD_MAX
			update_cs_base(1)                      # :66
			body_hb_idx = BODY_HB_IDX1             # :69
			if cs & 4:
				# :71-89 landed
				chain_hang = false
				body_hb_idx = BODY_HB_IDX2
				solid_clip_correction(0)           # :77 (false)
				vspd = 0
				_set_cells(1)                      # :80-86 tiles -> solid
				_falling_group(false)
				GameAudio.play("_BridgeCrumble")   # :88 dk_BridgeCrumble
			elif vspd >= 0x10:
				# :90-98 body collide the PC on the way down
				if player != null and not player.dead_flag:
					if touches_pc(player, body_box(), true) \
							and player.yt + player.hh() >= yt + 8:
						player.take_damage_from(xl + (ww >> 1), false, attack_level, -1, self)
	if yt >= (solid_h << 3) + 0x18:                # :104-108 cam_yb_max()+$18
		queue_free()
		return
	var body := body_box()
	solid_box = Rect2i(body)                       # update_body_hb_1a
	_chain_connected_prev = chain_connected        # :117
	position = Vector2(xl, yt)
	queue_redraw()


## GM updateY for GOs: apply the 4.4 vspd step, then add gravity with the
## positive-sign wrap guard (same kernel as falling_block.gd's _update_y).
func _update_y() -> void:
	if vspd == 0:
		vspd = (vspd + vspd_grav) & 255
		return
	step_y_44()
	var prev := vspd
	vspd = (vspd + vspd_grav) & 255
	if prev < 128:
		vspd = clampi(vspd, 0, 127)


## Chain-link art (BlockB_draw.gml:7-19): an 8x8 strip = right 4px of tile $15
## + left 4px of tile $16 of ts_Man_made_1a_WRB (draws at _XL=-4 and -4+8 into
## the 8-wide surface). Tile $15 = atlas (5,1) px (40,8); $16 = (6,1) px (48,8).
func _ensure_chain_tex() -> void:
	if _chain_tex != null:
		return
	var tex: Texture2D = load("res://assets/tilesets/ts_Man_made_1a_WRB.png")
	if tex == null:
		return
	var atlas := tex.get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.blit_rect(atlas, Rect2i(44, 8, 4, 8), Vector2i(0, 0))   # tile $15 right half
	img.blit_rect(atlas, Rect2i(48, 8, 4, 8), Vector2i(4, 0))   # tile $16 left half
	_chain_tex = ImageTexture.create_from_image(img)


func _ready() -> void:
	if chain_count > 0 and chain_hang:
		_chain = Node2D.new()
		_chain.material = chain_material
		_chain.show_behind_parent = true
		_chain.draw.connect(_draw_chain)
		add_child(_chain)


## BlockB_draw.gml:4-27: the links from Chain_YT down to the block, at x - 4, while it hangs.
func _draw_chain() -> void:
	if not (chain_hang and chain_connected):
		return
	_ensure_chain_tex()
	if _chain_tex != null:
		for i in chain_count:
			_chain.draw_texture(_chain_tex, Vector2(4, chain_yt + (i << 3) - yt))


func _draw() -> void:
	if _chain != null:
		_chain.queue_redraw()
	draw_gm(_tex, false)
