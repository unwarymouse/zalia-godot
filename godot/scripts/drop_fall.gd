class_name DropFall
extends GameObj
## The fall of an item (Item_update_vertical.gml), riding its ItemPickup as a child. The pickup
## owns the position; this holds the speed, the feet and what the item stands on.
##   on a floor: snap to it; anything but a P-bag that lands at vspd >= 14 bounces once
##   ($F0 from 48 up, else $F7, and 1 px up), the rest stays put ($FF, 0 after the +1);
##   every frame: vspd + 1 (1/16 px/f), then updateY. No speed limit. Only the fairy floats.

const WW := 8
const HH := 16

var is_pbag := false
var breaks := false            # ItmD0 / ItmE0 / ItmF0: solid_clip_correction's _C2
var _placed := false


## Gives `it` its fall; `host` is anything that holds the room's grids. The fairy gets none.
static func attach(it: ItemPickup, host: GameObj, vspd0 := 0) -> DropFall:
	if it.item_type == "_RFAIRY":
		return null
	var d := DropFall.new()
	d.is_pbag = it.item_type == "_PBAG"
	d.solid = host.solid
	d.solid_w = host.solid_w
	d.solid_h = host.solid_h
	d.break_tiles = host.break_tiles
	d.vspd = vspd0
	it.add_child(d)
	return d


func _init() -> void:
	set_cs_row(6)


## Takes over the item's place.
func _item() -> Node2D:
	var it := get_parent() as Node2D
	if it == null or solid_w <= 0:
		return null
	if not _placed and it is ItemPickup:
		_placed = true
		var nm: String = (it as ItemPickup).obj_name
		breaks = nm in ["ItmD0", "ItmE0", "ItmF0"]
		set_cs_row(int(CombatData.obj(nm, (it as ItemPickup).ver).get("cs_off", 6)))
	xl = int(it.position.x)
	yt = int(it.position.y)
	return it


func at_rest() -> bool:
	if _item() == null:
		return false
	update_cs_base(1)
	return vspd == 0 and cs & 4 != 0


func tick_fall() -> void:
	var it := _item()
	if it == null:
		return
	update_cs_base(1)                                    # Item_update.gml GO_update_cs
	if cs & 4:
		solid_clip_correction(1 if vspd != 0 and vspd < 128 else 0)
		if not is_pbag and vspd >= 14:
			vspd = 240 if vspd >= 48 else 247
			yt -= 1
		else:
			vspd = 255
	vspd = (vspd + 1) & 255
	step_y_44()
	it.position.y = yt


func ride_step(on: GameObj, dx: int, dy: int) -> void:
	var it := _item()
	if it == null:
		return
	super.ride_step(on, dx, dy)
	it.position = Vector2(xl, yt)
	position = Vector2.ZERO


func _on_breaking_floor(x1: int, x2: int, py: int) -> bool:
	if not breaks or break_tiles.size() != solid.size() or py < 0 or (py >> 3) >= solid_h:
		return false
	var row := (py >> 3) * solid_w
	return (break_tiles[row + (x1 >> 3)] & 255) in [160, 163, 168, 171] \
		or (break_tiles[row + (x2 >> 3)] & 255) in [160, 163, 168, 171]
