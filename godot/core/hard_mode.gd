class_name HardMode
## The port's own difficulty (REGISTER page, "DIFFICULTY": Normal or Hard). Nothing of it is in the
## original: in Normal no line of this file changes anything. What Hard does stands in the scripts
## named here; the rules the user gave are in PORT_HANDOFF.md §4r.
##   HardExtras   more enemies in palaces, caves and encounters
##   ItemGuard    a former boss before the item of palaces 1 to 5, and its door
##   HardBoss     bosses heal and call helpers
##   ShadowPhases Shadow Link's fight
##   EnemyVariant enemies with something added; adventures use them in Normal too

const SETTING := "_Hard_Mode"        # in the file's settings: 0 Normal, 1 Hard

## Tests and `--hard`: 1 on, 0 off, -1 = what the file says.
static var forced := -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else SaveGame.setting(SETTING, 0) == 1


## What a kill pays: half in Hard, an odd number rounded up so that nothing is worth nothing.
static func award(xp: int) -> int:
	return (xp + 1) >> 1 if on() and xp > 0 else xp


## Hard has no lives: one death ends the run. A run begins with this one.
const LIVES := 1

## A Link doll gives this instead of a life, with full health and magic.
const DOLL_XP := 1000


static func run_lives(normal: int) -> int:
	return LIVES if on() else normal


## The rows of the room Link enters, as _populate_spawns has them. `rows` is not to be changed, nor
## a row in it (they are the game's table): give back a new list with copies.
## Added rows need `_sdk`, `_pr`, `_pi` of their own (see HardExtras) and `_ovr` false.
static func room_rows(main: Node, rows: Array) -> Array:
	return HardExtras.add_rows(main, ItemGuard.change_rows(main, rows))


## An enemy that joins the room now, outside its spawn rows: helpers, and what a variant brings.
## `row` can hold what a spawn row can: "pal", "dir", "variant" ... Null without a free slot.
static func bring(main: Node, kind: String, ver: int, x: int, y: int, row := {}) -> GameObj:
	if main == null or not main.has_method("_make_regular_enemy"):
		return null
	var e: GameObj = main._make_regular_enemy(kind, ver, x, y, row)
	if e == null:
		return null
	e.add_to_group("spawned")
	e.set_meta("brought", true)
	main.add_child(e)
	return e
