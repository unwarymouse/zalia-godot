class_name SpriteMeta
## Sprite metadata from the GM data.win (godot/data/sprites_meta.json, baked by
## scripts/bake_sprites_meta.py): per-sprite [w, h, origin_x, origin_y] and the
## resource-order id -> name table. The GM draws every sprite at (anchor - origin)
## and mirrors about the anchor -- draw_gm() needs these origins.

static var _d := {}


static func _load() -> void:
	if not _d.is_empty():
		return
	var f := ModFiles.open("res://data/sprites_meta.json")
	_d = JSON.parse_string(f.get_as_text()) if f != null else {"sprites": {}, "order": {}}


## [w, h, origin_x, origin_y] for a sprite name (spr_*). Fallback: zeros.
static func info(name: String) -> Array:
	_load()
	return _d.get("sprites", {}).get(name, [0, 0, 0, 0])


## Resource-order sprite id (the decompiled GML's numeric refs) -> name.
static func by_id(id: int) -> String:
	_load()
	return str(_d.get("order", {}).get(str(id), ""))
