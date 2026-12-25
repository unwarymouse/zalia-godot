class_name DataService
extends Node
## Data — the typed data-registry service (autoload). Step-1 facade over the
## static loaders (CombatData/SpriteMeta/TileDB); the Resource-typed loaders
## from ARCHITECTURE.md §III.5 replace these bodies in a later step.


func _init() -> void:
	Svc.data = self

# ---- combat tables (combat.json) ----
func body_hb(idx: int) -> Array:
	return CombatData.body_hb(idx)


func shield_hb(idx: int) -> Array:
	return CombatData.shield_hb(idx)


func combat_obj(name: String, ver: int = 1) -> Dictionary:
	return CombatData.obj(name, ver)


func attack_damage(level: int) -> int:
	return CombatData.attack_damage(level)


func combat_const(key: String, dflt := 0) -> int:
	return CombatData.const_val(key, dflt)


func spell_bit(name: String) -> int:
	return CombatData.spell_bit(name)


func drop_class(name: String, ver: int = 1) -> int:
	return CombatData.drop_class(name, ver)


# ---- sprite manifest (sprites_meta.json) ----
func sprite_info(name: String) -> Array:
	return SpriteMeta.info(name)


func sprite_by_id(id: int) -> String:
	return SpriteMeta.by_id(id)
