class_name CSSensors
extends RefCounted
## Collision-sensor component (ARCHITECTURE.md §III component, migration step
## 6b). Owns the dg_CS_OFF point offsets (top/btm/rgt/lft point pairs), the
## one-way qualification flag, and the resulting `cs` bitmask; runs the
## GO_update_cs_1 scan by querying the host's solid grid, the solid objects + position. GameObj
## owns one and forwards cs_top/cs_btm/cs_rgt/cs_lft/oneway_uses_vsub/cs as
## properties, so every family's `x.cs_top = offs.top` assignment and every
## `cs & 4` read stays source-identical.
##
## The host is duck-typed (GameObj: .xl/.yt/.vspd/.solid_type, .inst_collide_solid_type ...) so
## core/ stays free of a scripts/ dependency. cs bits: 1 right, 2 left,
## 4 ground, 8 ceiling.

# sensor point-pair offsets from (xl, yt) — set by the owning family
var cs_top: Array = []
var cs_btm: Array = []
var cs_rgt: Array = []
var cs_lft: Array = []
## one-way qualification (uses_vspd_sub): GOs compare vspd>>4 (4.4); Link, Lowder, Megmat
## and Dark Link compare the whole vspd
var oneway_uses_vsub := true
var cs := 0
## cs_btm_inst: the solid object under the feet at the last floor test, or null
var btm_inst: Object = null


## Two-point solid probe (either sensor point hitting anything): csTop/Rgt/LftColliding.
func _probe(host, pts: Array) -> int:
	var a: Vector2i = Vector2i(host.xl, host.yt) + (pts[0] as Vector2i)
	var b: Vector2i = Vector2i(host.xl, host.yt) + (pts[1] as Vector2i)
	return host.inst_collide_solid_type(a.x, a.y) | host.inst_collide_solid_type(b.x, b.y)


## update_cs_btm_inst: the solid object under either foot, never the host itself; a platform
## only counts from above, and never for another platform.
func update_btm_inst(host, dy := 0) -> void:
	btm_inst = null
	if not host.any_solid_inst():
		return
	var a: Vector2i = Vector2i(host.xl, host.yt + dy) + (cs_btm[0] as Vector2i)
	var b: Vector2i = Vector2i(host.xl, host.yt + dy) + (cs_btm[1] as Vector2i)
	var inst = host.collide_solid_inst(a.x, a.y)
	if inst == null:
		inst = host.collide_solid_inst(b.x, b.y)
	if inst == null or inst == host:
		return
	if inst.solid_type == 2 and (host.solid_type == 2 or not _qual_oneway(host, a.y - (inst.yt & 7))):
		return
	btm_inst = inst


## csBtmColliding_1a: the object under the feet, else solid floors always and one-way floors
## only when qualified. The tiles are read inside the room's width (csBtmColliding.gml).
func btm_colliding(host, dy := 0) -> int:
	update_btm_inst(host, dy)
	if btm_inst != null:
		return btm_inst.solid_type
	var a: Vector2i = Vector2i(host.xl, host.yt + dy) + (cs_btm[0] as Vector2i)
	var b: Vector2i = Vector2i(host.xl, host.yt + dy) + (cs_btm[1] as Vector2i)
	var x1: int = maxi(0, (host.solid_w << 3) - 1)
	var v: int = host.inst_collide_solid_type(clampi(a.x, 0, x1), a.y) \
		| host.inst_collide_solid_type(clampi(b.x, 0, x1), b.y)
	if v == 0 or v & 1:
		return v
	return v if v & 2 and _qual_oneway(host, a.y) else 0


## csBtm_qual_oneway
func _qual_oneway(host, dist: int) -> bool:
	if host.vspd & 128:
		return false
	dist &= 7
	if dist < 4:
		return true
	if oneway_uses_vsub:
		return (dist - 1) <= (host.vspd >> 4)
	return (dist - 1) <= FixedMath.byte_to_int(host.vspd)


## GO_update_cs_1 (generic part). hspd_dir_now: -1/+1 facing of motion.
func scan(host, hspd_dir_now: int) -> void:
	cs = 0
	if _probe(host, cs_top) & 1:
		cs |= 8
	if btm_colliding(host):
		cs |= 4
	if hspd_dir_now > 0:
		if _probe(host, cs_rgt) & 1:
			cs |= 1
	elif _probe(host, cs_lft) & 1:
		cs |= 2
