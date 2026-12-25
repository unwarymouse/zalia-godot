class_name FallingBlockSpawner
extends Node2D
## GM obj 130 Spawner_FallingBlock (init2 + update). Rains FallingBlocks (obj
## 203) from one tile above the camera on a 16-frame cadence while its strip is
## on-screen. ver 1 picks columns from the NES RNG (dl_RandomOG, our GmRandom);
## ver 2 picks from a `_Clms`-wide strip. When the room holds a Kakusu014
## (obj 115) the spawner starts OFF and the switch drives is_active every tick
## (Kakusu014_update — Phase F sets `is_active` on us via the group).
##
## A dedicated class (not the shared Spawner) because the ver-2 strip anchoring
## and the RNG/occlusion column logic don't fit the enemy-emitter shape.

const SPAWNED_MAX := 6

var ver := 1
var is_active := true
var clms := 10
var grid_xl := 0
var world_ref: TileWorld
var pal_material: Material
var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0
var _xl := 0                     # its own box, for ocsH1
var _yt := 0
var _ww := 16


func place_px(px: int, py: int) -> void:
	position = Vector2(px, py)
	_yt = py


## Spawner_FallingBlock_init2: anchor the column strip. `has_kak014` = the room
## holds a Kakusu014 (obj 115) → start OFF (the switch drives us). `extras` =
## the spawn's raw extras list (ver 2 reads `_Clms<hex>`).
func setup(version: int, sx: int, has_kak014: bool, rm_w: int, extras) -> void:
	ver = version
	is_active = not has_kak014
	if ver == 1:
		clms = 10
		# GRID_XL = align16(xl) - 176 + (256 - 160) = align16(xl) - 80
		grid_xl = ((sx >> 4) << 4) - 80
	else:
		clms = 10
		if extras is Array:
			for e in extras:
				var es := str(e)
				var p := es.find("_Clms")
				if p >= 0:
					clms = _str_hex(es.substr(p + 5))
					break
		clms = clampi(clms, 1, (rm_w >> 4) - 1)
		var xcell := clampi(sx >> 4, 0, (rm_w >> 4) - clms)
		grid_xl = xcell << 4
	# init2: ver 2's box is the strip less 2 columns on each side (1 and half of it when narrow)
	_xl = sx
	if ver == 2:
		_xl = grid_xl
		_ww = clms << 4
		if clms > 4:
			_xl += 32
			_ww -= 64
		elif clms > 2:
			_xl += 16
			_ww = (clms >> 1) << 4


func tick(player: Player) -> void:
	if player == null or not is_active or GameObj.gcounter1 & 15:
		return
	if not GmView.ocs_h1(GmView.ocs(_xl + (_ww >> 1), _yt + 8, _ww, 16)):
		return
	# PalcB_007 and PalcE_007: the torches, the item and the spawner leave max(4, 6 - count) at 4
	var cap := 4 if ver == 1 else SPAWNED_MAX - 1
	if _live_blocks() >= cap:
		return
	var y1 := ((GmView.yt + 24) >> 4) << 4   # occlusion probe row
	var y2 := GmView.yt - 16                 # spawn row (one tile above view)
	for i in cap:
		if ver == 2 and GmEngineRng.irandom(15) < 6:  # Spawner_FallingBlock_update.gml:28 irandom(15) < 6
			continue
		var x: int
		if ver == 1:
			x = GmRandom.byte(1 + i) & 240
			x -= (256 - (clms << 4))
			if x < 0:
				continue
		else:
			x = GmEngineRng.irandom(clms - 1) << 4   # :44 irandom(CLMS - 1) << 4
		if (x >> 3) < 0 or (x >> 3) > (solid_w - 1):
			continue
		x += grid_xl
		# occlusion (update:51-58): skip if solid at the probe row, or if solid
		# two rows lower AND a live block already overlaps the spawn rect.
		var c1 := _solid_cell(x >> 3, y1 >> 3) != 0
		if not c1:
			c1 = _solid_cell(x >> 3, (y1 >> 3) + 2) != 0 and _block_overlap(x, y2, 16, 48)
		if c1:
			continue
		_spawn_block(x, y2 - 1)
		break


# --- helpers ---------------------------------------------------------------
func _live_blocks() -> int:
	var n := 0
	for b in get_tree().get_nodes_in_group("falling_blocks"):
		if is_instance_valid(b) and not (b.get("dead") == true):
			n += 1
	return n


func _spawn_block(x: int, y: int) -> void:
	var host := get_parent()
	if host == null:
		return
	# FallingBlock_init2.gml:17 -- PalcG raises the block's contact tier to $03
	# at RUNTIME; 0 = use the combat.json FaBlA 01 base (atk 1).
	var b := FallingBlock.make(pal_material, 3 if GameObj.area_prefix == "PalcG" else 0)
	b.solid = solid
	b.solid_w = solid_w
	b.solid_h = solid_h
	b.world_ref = world_ref
	b.place_px(x, y)
	b.add_to_group("enemies")                # ticked + counted as a GameObjectB
	b.add_to_group("spawned")
	b.add_to_group("falling_blocks")         # live-block cap
	GameObj.gm_slot_register(b, "FaBlA")     # its alternate frame for touching (:101-116)
	host.add_child(b)


func _solid_cell(cx: int, cy: int) -> int:
	if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
		return solid[cy * solid_w + cx]
	return 0


## collideRect(x, y, w, h, FallingBlock): any live block overlapping the rect.
func _block_overlap(x: int, y: int, w: int, h: int) -> bool:
	var rect := Rect2(x, y, w, h)
	for b in get_tree().get_nodes_in_group("falling_blocks"):
		if b is GameObj and rect.intersects(Rect2(b.xl, b.yt, 16, 16)):
			return true
	return false


static func _str_hex(s: String) -> int:
	var v := 0
	for i in s.length():
		var c := s.substr(i, 1).to_upper()
		var d := "0123456789ABCDEF".find(c)
		if d < 0:
			break
		v = (v << 4) | d
	return v
