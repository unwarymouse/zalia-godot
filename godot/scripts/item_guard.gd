class_name ItemGuard
extends EnemyVariant
## Hard: a former boss stands before the item of palaces 1 to 5. He is the boss's own script without
## what the room does for a boss: no gates, no pinned view, no music, no bar, an enemy's death.
##
## One saved fact decides everything: his row (ROW) is consumed in the list of the room. While it is
## not, the door is open to nobody and the item cannot be taken. Both look it up at every step, so a
## dead guard never leaves a shut door behind and a living one never has an open door.

const ROW := 800                    # his number in the room's rows: far above every row of the table
const WITH_ROW := 801               # and those of the ones who stand with him
const DOOR_FLASH := 16

## The item rooms of the original, and who stands there. "x", "y": the item's own row; "door": x of the
## key door; "out": the side of the door Link comes from. "keep": he never leaves these x. They end 32 px
## before the step at the way in, 128 px before the place where Link arrives, and for Helmethead 32 px
## before the Raft's block: from those edges a blade does not reach him.
## "with": who stands with him, [kind, version, x, y] (the user's order after playing, 2026-12-25). Ordinary enemies, not
## guards: the door asks for his death alone. The Stalfos hang under the ceiling as everywhere until Link is near.
const ROOMS := {
	"_PalcA_8": {"item": "ItmA0", "x": 144, "y": 184, "door": 288, "out": 1, "floor": 216, "keep": [320, 864],
		"who": {"obj": "Gooma01", "x": 676, "y": 168, "arena_x": 560}, "hp": 16, "attack": 2, "xp": 50,
		"with": [["StalA", 1, 560, 88], ["IrKnA", 1, 800, 184]]},
	"_PalcB_6": {"item": "ItmA1", "x": 144, "y": 176, "door": 288, "out": 1, "floor": 208, "keep": [320, 864],
		"who": {"obj": "Horsehead01", "x": 680, "y": 160, "arena_x": 560}, "hp": 24, "attack": 3, "xp": 100,
		"with": [["StalA", 2, 560, 80], ["StalA", 2, 800, 80]]},
	"_PalcC_12": {"item": "ItmA2", "x": 240, "y": 176, "floor": 208, "keep": [352, 864],
		"who": {"obj": "Helmethead01", "x": 744, "y": 176, "arena_x": 624}, "hp": 36, "attack": 3, "xp": 150, "shot": 2,
		"with": [["IrKnA", 1, 608, 176], ["IrKnA", 1, 816, 176]]},
	"_PalcD_10": {"item": "ItmA3", "x": 864, "y": 176, "door": 712, "out": -1, "floor": 208, "keep": [160, 704],
		"who": {"obj": "Rebonack01A", "x": 544, "y": 176, "arena_x": 384}, "hp": 12, "attack": 4, "xp": 0},
	"_PalcE_1A": {"item": "ItmA4", "x": 144, "y": 176, "door": 288, "out": 1, "floor": 208, "keep": [320, 576],
		"who": {"obj": "Carock01", "x": 496, "y": 160, "arena_x": 448}, "hp": 8, "attack": 3, "xp": 250, "shot": 3},
}
const KNIGHT := {"hp": 40, "xp": 200}                     # Rebonack on foot: he is the one who has to die
## Carock is wounded only by REFLECT, which a shuffled game may give later than the Flute or behind it.
const NO_REFLECT := {"keep": [320, 864], "who": {"obj": "Gooma01", "x": 676, "y": 160, "arena_x": 560},
	"hp": 72, "attack": 4, "xp": 250, "shot": 0}
const SHUFFLES := ["_Randomize_Spell_Locations", "_Randomize_Spell_Cost", "_Randomize_Item_Locations", "_Randomize_Dungeon_Locations",
	"_Randomize_Dungeon_Room", "_Randomize_Dungeon_Boss", "_Randomize_Town_Locations", "_Randomize_Scene"]

var guard_room := ""
var guard_keep := []                # empty: he keeps his place by himself
var guard_shot := 0                 # strength of what he shoots, 0 = as it is
var guard_flash := -1               # frames he still flashes, because Link touched his door


static func _plan(room: String) -> Dictionary:
	var at: Dictionary = ROOMS.get(room, {}).duplicate()
	if room == "_PalcE_1A" and SHUFFLES.any(func(k: String) -> bool: return SaveGame.setting(k) != 0):
		at.merge(NO_REFLECT, true)
	return at


## Whether the guard of `room` still has to be beaten ("" = a door or an item without one).
static func holds(room: String) -> bool:
	return room != "" and not SaveGame.is_consumed(room, ROW)


## The guard comes in and everybody who would fight beside him stays away; the torches burn, for in the
## dark of palace 1 he would be black on black. Only where the room is still as the original has it, its
## item not taken and its door not open. Once he is dead the room is the original's again.
static func change_rows(main: Node, rows: Array) -> Array:
	var room := str(main.get("current_room"))
	if not ROOMS.has(room) or not holds(room) or RandoData.scene_swap(room) != room:
		return rows
	if rows.any(func(r: Dictionary) -> bool: return r.has("target_i")):      # counts the rows as they are (an adventure's)
		return rows
	var at := _plan(room)
	var out: Array = []
	var found := 0
	var known := rows.all(func(r: Dictionary) -> bool: return r.has("_sdk"))      # dark rooms have it already
	for r: Dictionary in (rows if known else main.scene_annotate(rows, room)):
		var o := str(r.obj)
		if GameObj.GOB1_OBJS.has(o) or main.SPAWNER_MAP.has(o):
			continue
		var c := r.duplicate()
		if not c.has("_pr"):                      # each keeps its number though some are gone
			c.merge({"_pr": room, "_pi": int(c["_ai"]), "_ovr": true})
		var open := SaveGame.is_consumed(room, int(c["_pi"]))
		if o == at.item and int(c.x) == at.x and int(c.y) == at.y and not open:
			c["guard"] = "item"
			found += 1
		elif o == "LoDoA" and int(c.x) == at.get("door", -1) and int(c.ver) == 1 and not open:
			c["guard"] = "door"
			found += 1
		elif o == "TorchA":
			c["lit"] = true
		out.append(c)
	if found != 1 + int(at.has("door")) or not _fits(main.player, at):
		return rows
	var g: Dictionary = at.who.duplicate()
	g.merge({"ver": 1, "trigger": "PRIO", "guard": "boss", "_sdk": room + "_GUARD", "_pr": room, "_pi": ROW, "_ovr": false})
	out.append(g)
	var n := 0
	for w: Array in at.get("with", []):
		out.append({"obj": w[0], "ver": w[1], "x": w[2], "y": w[3], "trigger": "PRXM", "_sdk": "%s_GUARD%02X" % [room, n],
			"_pr": room, "_pi": WITH_ROW + n, "_ovr": false})
		n += 1
	return out


## His stretch of floor is whole and nothing is in his way (an adventure can have built the room anew).
static func _fits(p: Player, at: Dictionary) -> bool:
	for c in range(int(at.keep[0]) >> 3, int(at.keep[1]) >> 3):
		var row: int = at.floor >> 3
		if (row + 1) * p.solid_w > p.solid.size() or c >= p.solid_w or not (p.solid[row * p.solid_w + c] & 1):
			return false
		for r in range(row - 6, row):
			if p.solid[r * p.solid_w + c] & 255:
				return false
	return true


## Main has made the object of a row with "guard".
static func dress(node: Node2D, row: Dictionary, _main: Node) -> void:
	var room := str(row["_pr"])
	if node is LockedDoor or node is ItemPickup:
		node.guard_room = room
		return
	var at := _plan(room)
	var e := node as GameObj
	var d: BossDirector = e.get("director")
	d.quiet = true
	d.st = BossDirector.St.DUEL
	if e is BossHelmethead:
		e.head_order = ["1", "2", "3"]
	_post(e, room, {"hp": at.hp, "xp": at.xp, "attack": at.attack}, at.keep, at.get("shot", 0))


static func _post(e: GameObj, room: String, own: Dictionary, keep: Array, shot := 0) -> void:
	var g := ItemGuard.new()
	g.guard_room = room
	g.guard_keep = keep
	g.guard_shot = shot
	e.added = g
	e.remove_from_group("boss")                   # no pinned view, no healing, no helpers
	e.add_to_group("item_guard")
	e.own = own                                   # it wins over whatever his script sets later on
	e.set_vitals(1, 0)
	e.attack_level = e.attack_level
	e.react_thunder = 0                           # an adventure's numbers for the boss are not his
	e.react_spell = 0


## His door, each step: true = it stays shut. It throws Link back to the side he came from, never
## through, and a real fairy too, whom doors let pass otherwise.
static func shut(door: LockedDoor, player: Player, touch: bool) -> bool:
	if not holds(door.guard_room):
		return false
	if touch:
		var out: int = ROOMS[door.guard_room].out
		if player.control1_timer == 0:
			GameAudio.play("_StrikeSolid", door)
			for e in door.get_tree().get_nodes_in_group("item_guard"):
				(e.added as ItemGuard).guard_flash = DOOR_FLASH
		player.control1_timer = 24
		player.pushback(door.xl + 4 - 64 * out, 4)
		if player.is_fairy:
			player.xl = door.xl + (8 if out > 0 else -Player.WW)
	return true


## Right after his own step.
func tick(e: GameObj, _player: Player, _main: Node) -> void:
	if e is BossRebonack and e.dismounted:
		_dismounted(e)
		return
	if e.dstate != GameObj.DState.NORMAL:
		return
	if not guard_keep.is_empty():
		var wide: int = BossRebonack.WW if e is BossRebonack else GameObj.gm_dims(e).x
		var x := clampi(e.xl, guard_keep[0], guard_keep[1] - wide)
		if x != e.xl:
			e.xl = x
			e.position.x = x
			e.hspd = 0
	if guard_shot != 0:                           # his own, and what the heads he lost shoot: always 1
		for p in e.get_tree().get_nodes_in_group("goc"):
			if p is Projectile and is_instance_valid(p.owner_go):
				p.attack_level = guard_shot if p.owner_go == e else 1
	if guard_flash > 0:
		Palette.flash(e, Palette.flash_phase(guard_flash))
		guard_flash -= 1
	elif guard_flash == 0:
		guard_flash = -1
		e.pal_flash()


## The knight takes over as the guard. The horse goes its way, but not through the door.
func _dismounted(horse: BossRebonack) -> void:
	var k := horse._knuckle
	if k != null and is_instance_valid(k) and k.added == null:
		horse.remove_from_group("item_guard")
		_post(k, guard_room, KNIGHT, [])
		k.spawn_idx = ROW
		k.persist_room = guard_room
	if horse.xl < guard_keep[0] or horse.xl + BossRebonack.WW > guard_keep[1]:
		horse.horse_parked = true


## His death begins. As he is no boss any more, die_start goes on as for an enemy.
func died(e: GameObj) -> void:
	SaveGame.mark_consumed(guard_room, ROW)
	e.is_boss = false
	e.death_body_size = GameObj.gm_dims(e)
	if e is BossHorsehead or e is BossGooma:
		e.state = 0                               # no swing from a dying hand
	if not ROOMS[guard_room].has("door"):
		GameAudio.play("_Open_LockedDoor", e)     # the item is solid from now on
	for f in e.get_tree().get_nodes_in_group("enemies"):
		if f is EnemyFenser and f.is_from_helmethead:
			f.die_start()
