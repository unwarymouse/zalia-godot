class_name CombatData
## Loads godot/data/combat.json (extract_combat.py output): hitbox tables,
## per-object combat rows, attack-damage list, and the constants that drive
## the fidelity port. Static + lazy so any script can read it.

static var _d := {}


static func _load() -> void:
	if not _d.is_empty():
		return
	var f := ModFiles.open("res://data/combat.json")
	if f != null:
		_d = JSON.parse_string(f.get_as_text())


## body_hb / shield_hb row -> [xoff, yoff, w, h, r] (0s if missing).
static func body_hb(idx: int) -> Array:
	_load()
	return _d.get("body_hb", {}).get(str(idx), [0, 0, 0, 0, 0])

static func shield_hb(idx: int) -> Array:
	_load()
	return _d.get("shield_hb", {}).get(str(idx), [0, 0, 0, 0, 0])


## dg_CS_OFF row: top 1/2, bottom 1/2, right 1/2, left 1/2, x then y. Empty if none.
static func cs_row(idx: int) -> Array:
	_load()
	return _d.get("cs_off", {}).get(str(idx), [])


## Per-object combat row for a given version ("01".."0N"); falls back to "01".
static func obj(name: String, ver: int = 1) -> Dictionary:
	_load()
	var o: Dictionary = _d.get("objects", {}).get(name, {})
	var key := "%02X" % ver
	return o.get(key, o.get("01", {}))


## Sword damage for an attack level (f.level_atk), clamped to the table.
static func attack_damage(level: int) -> int:
	_load()
	var t: Array = _d.get("attack_damage", [2])
	return int(t[clampi(level, 0, t.size() - 1)])


## Enemy contact damage (PC_take_damage): dg_enemy_damage[atk_lvl][pc_lvl-1].
## atk_lvl = enemy attack_level (0-15), pc_lvl = f.level_lif (1-9).
## Routed through the LIVE table (task #203 R4b): rando `_Enemy_Damage` rows
## overlay StatTables.enemy_damage; vanilla falls straight through here.
static func enemy_damage(atk_lvl: int, pc_lvl: int) -> int:
	return StatTables.enemy_damage_for(atk_lvl, pc_lvl)


## The combat.json default grid (the GM data_stat_damage values, no overlay).
static func enemy_damage_default(atk_lvl: int, pc_lvl: int) -> int:
	_load()
	var t: Array = _d.get("enemy_damage", [])
	if t.is_empty():
		return 16
	var row: Array = t[clampi(atk_lvl, 0, t.size() - 1)]
	return int(row[clampi(pc_lvl - 1, 0, row.size() - 1)])


static func const_val(key: String, dflt := 0) -> int:
	_load()
	return int(_d.get("consts", {}).get(key, dflt))


static func spell_bit(name: String) -> int:
	_load()
	return int(_d.get("spell_bits", {}).get(name, 0))


## Drop class for kill-count drops: 0 none, 1 JAR1|BAG1 (type1), 2 JAR2|BAG3 (type2).
static func drop_class(name: String, ver: int = 1) -> int:
	var own := Balance.of(name, ver)
	if own.has("drop"):
		return own.drop
	match str(obj(name, ver).get("drop_tag", "")):
		"DRPb": return 1
		"DRPc": return 2
	return 0


## dl_ProjVuln for an enemy OBJVER (object name + hex2 ver, e.g. "IrKnA01"):
## the reflected-projectile OBJVERs that can hurt it (data_REFLECT_vuln rows,
## GameObjectData_Create.gml:842-1347; loaded by GameObject_create.gml:92-101
## while g.mod_REFLECT_more_obj, 1 in the shipped build). An OBJVER with no row
## gets an empty list — no reflected shot damages it.
static func reflect_vuln(objver: String) -> Array:
	_load()
	return _d.get("reflect_vuln", {}).get(objver, [])
