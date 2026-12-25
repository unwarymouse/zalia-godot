class_name EnemyDef
extends Resource
## Typed per-enemy static definition (ARCHITECTURE.md §III.5) — the config a
## composed enemy is built from: sprites, palette, vitals, body size, and
## family-specific brain params. Replaces the scattered per-family `match`
## statements and untyped enemies.json Dictionary access with one typed
## Resource. Version-specific values (e.g. a v2 palette) are resolved by each
## family's registry into a concrete def before it is applied.
##
## Migration step 5a introduces this on the EnemyFloat pilot; the rest of the
## cast adopts it family by family, and the components (Motion44/Health/...)
## will consume the same def.

@export var id := ""             # object name, e.g. "BubbA"
@export var kind := 0            # family enum value (interpreted per family)
@export var body_size := 16      # px; selects the CS sensor row / body box
@export var hp := 0              # 0 = keep default vitals (no set_vitals call)
@export var xp := 0
@export var palette := ""        # "ORG"/"RED"/"BLU"/"PUR" ("" = leave as-is)
@export var sprite_a := ""       # bare sprite name (no path / _0.png suffix)
@export var sprite_b := ""       # "" = reuse sprite_a
@export var walk_speed := 0      # byte px-speed (4.4); 0 = family default
@export var projectile := ""     # GOC kind fired (ambush/caster/emplace/jumper)
@export var sword_immune := false
@export var counter_init := 0
@export var bounce_speed := 0    # >0: BubbA-style random initial velocity


## Typed bridge from an enemies.json entry (the flat GM-extracted schema) into
## a def. Reads the common fields; families layer their own extras on top.
## Missing keys default so it is safe for any entry.
static func from_json(e: Dictionary) -> EnemyDef:
	var d := EnemyDef.new()
	d.hp = int(e.get("hp", 0))
	d.xp = int(e.get("xp", 0))
	d.palette = str(e.get("pal", ""))
	d.sprite_a = str(e.get("spr_a", ""))
	d.sprite_b = str(e.get("spr_b", ""))
	d.walk_speed = int(e.get("speed", 0))
	d.projectile = str(e.get("projectile", ""))
	d.body_size = 32 if int(e.get("h", 16)) > 16 else 16
	return d
