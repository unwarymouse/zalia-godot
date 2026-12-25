class_name GameService
extends Node
## Game — run-state service (autoload). Step-1 facade over the Player and
## GameObj statics (the "f"/"g" split from the GM game: file state + world
## context). State migrates INTO this node in a later step; until then every
## read/write lands on the legacy statics so behavior is unchanged.


func _init() -> void:
	Svc.game = self

# ---- file state (GM `f`) ----
var hp: int:
	get: return Player.hp
	set(v): Player.hp = v

var hp_max: int:
	get: return Player.HP_MAX
	set(v): Player.HP_MAX = v

var mp: int:
	get: return Player.mp
	set(v): Player.mp = v

var mp_max: int:
	get: return Player.MP_MAX
	set(v): Player.MP_MAX = v

var xp: int:
	get: return Player.xp
	set(v): Player.xp = v

## Keys are per-dungeon since session 18 (get_key_count model): the facade
## reads the CURRENT dungeon's count; writes set it.
var keys: int:
	get: return Player.key_count()
	set(v): Player.keys_by_dungeon[Player.current_dungeon] = v

var items: int:
	get: return Player.items
	set(v): Player.items = v

var lives: int:
	get: return Player.lives
	set(v): Player.lives = v

var spells_learned: int:
	get: return Player.spells_learned
	set(v): Player.spells_learned = v

var spells_active: int:
	get: return Player.spells_active
	set(v): Player.spells_active = v

var atk_level: int:
	get: return Player.atk_level
	set(v): Player.atk_level = v

var skills: int:
	get: return Player.skills
	set(v): Player.skills = v

var palaces_done: int:
	get: return Player.palaces_done
	set(v): Player.palaces_done = v

# ---- world context (GM `g`) ----
var dungeon_scene: bool:
	get: return GameObj.dungeon_scene
	set(v): GameObj.dungeon_scene = v

var area_prefix: String:
	get: return GameObj.area_prefix
	set(v): GameObj.area_prefix = v
