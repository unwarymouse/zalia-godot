class_name EnemyVariant
extends RefCounted
## An enemy of the game with other numbers and something added: data/variants.json, which an
## adventure can extend with a file of the same name. A spawn row asks for one with "variant".
##
## An entry: {"name", "kind", "ver", and where they differ from the kind's own "pal" (ORG RED BLU PUR),
## "hp", "xp", "attack", "speed" (only kinds with walk_hspd), "abilities": [ability, ...]}.
## An ability: {"do": a key of BLOCKS, "when": a key of WHEN, "flash": 0..32 frames of warning before it,
## "rest": frames until it can come again} and the settings of its block and its moment. What is missing
## has the first value given here (for numbers: [default, least, most]).
## "armour" has no moment, no warning and no rest: it holds always.
## Where block and moment have a setting of the same name, the plain name is the block's and the moment's has
## "when_" before it (when_key): {"do": "burst", "when": "every", "when_frames": 128, "frames": 16}, and
## {"do": "mend", "when": "link_jumps", "when_within": 96, "within": 96}.
##
## More that an entry can have:
##   "hp_times", "xp_times"  so many times what its kind has in this room, in place of "hp" and "xp"
##   "beam", "fire", "thunder", "drop"  as in data/balance.json
## and for Hard, which looks for something stronger than what stands in a room:
##   "hard": true            it may be taken
##   "for": [1, 2]           in place of these versions of its kind; missing: its own version
##   "not_low": true         not where the ceiling is only 48 px above the floor: there Link can neither jump
##                           its shot nor thrust down at it
##   "areas": ["PalcD"]      only in rooms whose names begin like that; missing: everywhere
##
## The settings in words:
##   shoot   "height" head: Link's shield stops it standing, knee: crouching, own: where this kind shoots from.
##           "dir" link: level, to the side where Link is; both: one each way. "strength" 0: the shot's own.
##           "most": nothing new while so many of its shots are out. "far": not when Link is nearer.
##           When it dies, all its shots leave within 32 frames: longer gaps, then the warning, are cut down to that.
##   burst   "hspd", "vspd" in 1/16 px a frame. It ends at walls, ledges and before Link ("over": behind him).
##           "strike": its own blow, throw or charge comes with it (STRIKES).
##   bring   so many of an enemy, never more than "count" alive at once; "hp" 0: their own. With "flame" it is
##           a fire instead, which stands so many frames.
##   armour  1: the sword clanks off when Link strikes like that, 0: it wounds, past a shield of its own too.
##   after_attack is the end of its blow or throw; for the Girubokku the moment its eye opens, for the Mago and
##           the Wizard their spell. "every" goes by its own frames and has no rest.

const FILE := "res://data/variants.json"

const WHEN := {
	"every": {"label": "every so often", "frames": [128, 32, 1024]},
	"after_attack": {"label": "at the end of its own attack"},
	"wounded": {"label": "after it was wounded"},
	"blocked": {"label": "when its shield stopped a blow", "times": [1, 1, 5]},
	"link_jumps": {"label": "when Link jumps near it", "within": [96, 32, 240]},
	"link_between": {"label": "when Link stands at a distance", "from": [48, 0, 240], "to": [72, 16, 240]},
	"landing": {"label": "when it lands"},
	"dies": {"label": "when it dies"},
}
const BLOCKS := {
	"shoot": {"label": "Shoot",
		"shot": ["rock1", "rock2", "spear", "boomerang", "bullet1", "bullet2", "fireball1", "fireball2", "axe", "bolo", "mace1",
			"mace2", "soundwave", "swordbeam_e", "flame1"],
		"count": [1, 1, 5], "gap": [16, 4, 64], "height": ["own", "head", "knee"],
		"dir": ["face", "link", "both", "down"], "strength": [0, 0, 15], "most": [1, 1, 8], "far": [0, 0, 240]},
	"burst": {"label": "Dash or jump",
		"hspd": [24, 0, 48], "vspd": [0, 0, 80], "frames": [16, 4, 64], "dir": ["link", "away", "over"], "strike": [0, 0, 1]},
	"bring": {"label": "Bring",
		"what": "kind", "ver": [1, 1, 9], "count": [1, 1, 5], "hp": [0, 0, 255], "flame": [0, 0, 1024], "strength": [0, 0, 15]},
	"armour": {"label": "Armour",
		"stand": [1, 0, 1], "crouch": [1, 0, 1], "down": [1, 0, 1], "up": [1, 0, 1]},
	"mend": {"label": "Heal others",
		"hp": [4, 1, 64], "within": [96, 16, 480]},
}
## Every ability but armour has these two: [default, least, most]
const FLASH := [16, 0, 32]
const REST := [64, 0, 1024]
## The numbers of an entry: [least, most]
const NUMBERS := {"hp": [1, 960], "hp_times": [1, 8], "xp": [0, 9999], "xp_times": [1, 8], "attack": [0, 15],
	"speed": [1, 64], "drop": [0, 2], "thunder": [0, 3]}

## Blocks that a kind cannot use. A dash is for what walks or hops under gravity; the sword does nothing to
## the four without armour anyway (Balance.NO_EFFECT).
const NOT_FOR := {
	"burst": ["GeruB", "Snaraa", "Balshot01", "Ache01", "DeelA", "LeevA", "ZoraA", "MagoA", "WizaA", "BubbA", "Ra__A",
		"Moa_A", "Moa_B", "GiruA", "Boon01", "Atta01", "GeldA", "Mau_A", "MobyA", "Wheep", "Boggnipp01", "MagnA",
		"Aruroda01", "GlzmA", "Blaze01", "Bago01", "Bagin01", "MegmA"],
	"armour": ["BubbA", "WizaA", "GlzmA", "GeruB"],
}
## Kinds with a blow, a throw or a charge that a burst can call
const STRIKES := ["IrKnA", "GeruA", "MoblA", "GoriA", "DairA", "StalA", "FokkA", "Stallakk", "GumaA", "DoomA"]
## Kinds for which this moment never comes. after_attack: they have no attack that _attacking sees, a Stallakk's charge has
## no end (Stallakk_update.gml), and a Leever's is over deep in the ground. landing: nothing pulls these down onto a floor.
## (A walker lands too, where it steps off a ledge or a burst makes it jump.)
const NEVER := {
	"after_attack": ["Aruroda01", "Atta01", "Bago01", "Blaze01", "BoBoA", "Boggnipp01", "Bot_A", "BubbA", "DeelA", "GeldA",
		"GlzmA", "LeevA", "LowdA", "MagnA", "MegmA", "Moa_A", "Moa_B", "MobyA", "Myu_A", "Ra__A", "Snaraa", "Stallakk",
		"TektA", "Wheep", "WosuA"],
	"landing": ["Ache01", "Boon01", "GeldA", "GeruB", "GiruA", "GlzmA", "LeevA", "MagnA", "MagoA", "Mau_A", "Moa_A", "MobyA",
		"Ra__A", "Snaraa", "Wheep", "WizaA"],
}
## No enemies, or part of a wall: something else moves it, or it stands only where a room has it (EnemyBalshot)
const NO_KIND := ["Blooby", "Eyenocc", "Tyell", "Balshot01"]
const FAST := ["MegmA", "LowdA", "WosuA", "Stallakk"]      # kinds with walk_hspd
## It can only dash: its script counts vspd in whole pixels (Lowder_update.gml, GO_update_y2)
const NO_JUMP := ["LowdA"]
## These cannot fall: their scripts hold them level or turn them round
const NO_FALL := ["rock2", "boomerang", "mace2"]

const STANCES := {"stand": 1, "crouch": 2, "down": 4, "up": 8}     # Player.attack_bits()


# ------------------------------------------------------------------ the table

static var _table := {}
static var _read := false
static var _said := {}
static var _kinds := {}        # kind -> its versions
static var _asked = null       # what faults() has found so far; null = nobody asks, and the log says it


static func forget() -> void:
	_read = false


static func _all_of_them() -> Dictionary:
	if not _read:
		_read = true
		_table = {}
		var d = JSON.parse_string(ModFiles.text(FILE))
		for k in d if d is Dictionary else {}:
			var v := _checked(str(k), d[k])
			if not v.is_empty():
				_table[str(k)] = v
	return _table


static func ids() -> Array:
	return _all_of_them().keys()


## The entry with everything in it that is missing in the file; {} = there is none. Not to be changed.
static func entry(id: String) -> Dictionary:
	return _all_of_them().get(id, {})


static func known(id: String) -> bool:
	return _all_of_them().has(id)


## The names of the variants Hard may use for this kind and version ("hard": true in their entry); with
## `room` only those that belong there.
static func upgrades(kind: String, ver: int, room := "") -> Array[String]:
	var out: Array[String] = []
	var at := room.trim_prefix("_")
	for id: String in _all_of_them():
		var v: Dictionary = _table[id]
		if v.hard and v.kind == kind and ver in v["for"] and (at == "" or v.areas.is_empty()
				or v.areas.any(func(a: String) -> bool: return at.begins_with(a))):
			out.append(id)
	return out


## A spawn row for the variant at this place: obj, ver, x, y, pal, variant. x and y are those of a row of its
## kind: the versions of a kind are all of one size.
static func row(id: String, x: int, y: int) -> Dictionary:
	var v := entry(id)
	if v.is_empty():
		return {}
	var out := {"obj": v.kind, "ver": v.ver, "x": x, "y": y, "variant": id}
	if v.has("pal"):
		out.pal = v.pal
	return out


## What the setting `k` of a moment is called in an ability with this block
static func when_key(block: String, k: String) -> String:
	return "when_" + k if BLOCKS.get(block, {}).has(k) else k


static func allowed(kind: String, block: String) -> bool:
	return not kind in NOT_FOR.get(block, [])


## What the game leaves out of this entry, each sentence once, without a line in the log: for the editor, which may ask
## as often as it likes. Of a kind that does not exist the game reads no more; here its abilities are looked at as well.
static func faults(id: String, d: Variant) -> Array:
	_asked = []
	if _checked(id, d).is_empty() and d is Dictionary:
		var all = d.get("abilities", [])
		if all is Array:
			for a in all:
				_checked_ability(id, str(d.get("kind", "")), a)
		else:
			_bad(id, "abilities has to be a list [ ]")
	var out: Array = _asked
	_asked = null
	return out


static func _bad(id: String, what: String) -> void:
	if _asked != null:
		if not what in _asked:
			_asked.append(what)
		return
	var s := "variants.json: \"%s\": %s; this is left out" % [id, what]
	if _said.has(s):
		return
	_said[s] = true
	push_warning(s)
	if not ModFiles.roots.is_empty():
		ModFiles.say(s)                        # for whoever makes the adventure


static func _is_kind(kind: Variant, ver: int) -> bool:
	if _kinds.is_empty():
		var all: Dictionary = JSON.parse_string(ModFiles.read("res://data/entity_kinds.json")).kinds
		for k: String in all:
			if all[k].group == "Enemies" and not k in NO_KIND:
				_kinds[k] = all[k].vers
		CombatData.obj("")                      # reads its table
	return kind is String and _kinds.has(kind) \
		and (str(ver) in _kinds[kind] or CombatData._d.objects.get(kind, {}).has("%02X" % ver))


## The number `d` has for `k`, or `otherwise` when there is none that can be used
static func _number(id: String, d: Dictionary, k: String, otherwise: int, least: int, most: int) -> int:
	if not d.has(k):
		return otherwise
	var n = d[k]
	if (n is float or n is int) and n >= least and n <= most:
		return int(n)
	_bad(id, "%s has to be a number from %d to %d" % [k, least, most])
	return otherwise


static func _checked(id: String, d: Variant) -> Dictionary:
	if not d is Dictionary:
		_bad(id, "it has to be a table { }")
		return {}
	var ver := _number(id, d, "ver", 1, 1, 255)
	if not _is_kind(d.get("kind"), ver):
		_bad(id, "there is no enemy %s in version %d" % [d.get("kind"), ver])
		return {}
	var kind: String = d.kind
	var none: Array = Balance.NO_EFFECT.get(kind, [])
	var out := {"name": str(d.get("name", id)), "kind": kind, "ver": ver, "abilities": [], "areas": [], "for": []}
	for k: String in NUMBERS:
		var n := _number(id, d, k, -1, NUMBERS[k][0], NUMBERS[k][1])
		if n < 0:
			continue
		if k.trim_suffix("_times") in none or k == "speed" and not kind in FAST:
			_bad(id, "%s does nothing for this enemy" % k)
		else:
			out[k] = n
	for k: String in ["hard", "not_low", "beam", "fire"]:
		if d.has(k) and not d[k] is bool:
			_bad(id, "%s has to be true or false" % k)
		elif d.has(k) and not k in none:
			out[k] = d[k]
	out.hard = out.get("hard", false)
	out.not_low = out.get("not_low", false)
	if d.get("pal") is String and d.pal in Balance.COLOURS:
		out.pal = d.pal
	elif d.get("pal") != null:
		_bad(id, "the colour has to be one of %s" % ", ".join(Balance.COLOURS))
	for k: String in ["for", "areas"]:
		var l = d.get(k, [])
		for x in l if l is Array else [null]:
			if k == "for" and (x is float or x is int):
				out[k].append(int(x))
			elif k == "areas" and x is String:
				out[k].append(x)
			else:
				_bad(id, "%s has to be a list of %s" % [k, "versions" if k == "for" else "words"])
	if out["for"].is_empty():
		out["for"].append(ver)
	var all = d.get("abilities", [])
	if not all is Array:
		_bad(id, "abilities has to be a list [ ]")
		all = []
	for a in all:
		var c := _checked_ability(id, kind, a)
		if not c.is_empty():
			out.abilities.append(c)
	return out


static func _checked_ability(id: String, kind: String, a: Variant) -> Dictionary:
	if not a is Dictionary or not a.get("do") is String or not BLOCKS.has(a.do):
		_bad(id, "there is no ability %s" % [a.get("do") if a is Dictionary else a])
		return {}
	if not allowed(kind, a.do):
		_bad(id, "%s cannot have %s" % [kind, a.do])
		return {}
	var out := {"do": a.do}
	_settings(id, a, BLOCKS[a.do], out)
	if a.do == "armour":
		return out
	if not a.get("when") is String or not WHEN.has(a["when"]):
		_bad(id, "there is no moment %s" % [a.get("when")])
		return {}
	out["when"] = a["when"]
	_settings(id, a, WHEN[a["when"]], out, a.do)
	out.flash = _number(id, a, "flash", FLASH[0], FLASH[1], FLASH[2])
	out.rest = _number(id, a, "rest", REST[0], REST[1], REST[2])
	if a.do == "bring" and out.flame == 0 and not _is_kind(out.what, out.ver):
		_bad(id, "there is no enemy %s in version %d to bring" % [out.what, out.ver])
		return {}
	if a.do == "bring" and out.hp > 0 and "hp" in Balance.NO_EFFECT.get(out.what, []):
		_bad(id, "hp does nothing for %s" % out.what)
		out.hp = 0
	if a.do == "burst" and out.vspd > 0 and kind in NO_JUMP:
		_bad(id, "%s cannot jump" % kind)
		out.vspd = 0
	if a.do == "shoot" and out.dir == "down" and out.shot in NO_FALL:
		_bad(id, "%s cannot fall" % out.shot)
		out.dir = BLOCKS.shoot.dir[0]
	return out


## `beside`: for the settings of a moment, the block they stand together with
static func _settings(id: String, a: Dictionary, of: Dictionary, out: Dictionary, beside := "") -> void:
	for s: String in of:
		if s == "label":
			continue
		var k := when_key(beside, s)
		if of[s] is String:                    # the name of an enemy
			out[k] = str(a.get(k, ""))
		elif of[s][0] is String:
			out[k] = of[s][0]
			if a.get(k) is String and a[k] in of[s]:
				out[k] = a[k]
			elif a.has(k):
				_bad(id, "%s has to be one of %s" % [k, ", ".join(of[s])])
		else:
			out[k] = _number(id, a, k, of[s][0], of[s][1], of[s][2])


# ------------------------------------------------------------------ on an enemy

## One of its abilities and how far it is with it
class Act:
	var a: Dictionary
	var at: String             # its moment
	var every := 0             # and the settings of that which a block can have too (when_key)
	var near := 0
	var rest := 0              # frames until it can come again
	var warn := 0              # frames of warning left
	var left := 0              # shots of this volley still to come
	var gap := 0
	var count := 0             # frames for "every", blows for "blocked"
	var out: Array = []        # its shots, or what it brought

	func _init(what: Dictionary) -> void:
		a = what
		at = what["when"]
		every = what.get(EnemyVariant.when_key(what["do"], "frames"), 0)
		near = what.get(EnemyVariant.when_key(what["do"], "within"), 0)

	func still_out() -> int:
		out = out.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.is_queued_for_deletion())
		return out.size()


var id := ""
var _acts: Array[Act] = []
var _dash := {}                # the burst it is in
var _open := 0                 # with armour: the stances that wound all the same
# What happened since the last look
var _hp := -1
var _hurt := false
var _busy := false
var _air := 0                  # frames off the ground
var _link_ogr := 0
var _blow := false             # Link's sword clanked off it
var _since_blow := 255
var _now := {}                 # the moments of this frame


## Main has made the enemy and given it its table values (set_combat). A row whose enemy the shuffle has
## exchanged gives what stands there now, without the variant. Anywhere else that is a slip in an adventure: the log says so.
static func apply(e: GameObj, id: String) -> void:
	var v := entry(id)
	var kind := e.own_of.get_slice(":", 0)
	if v.is_empty():
		ModFiles.say("variants.json has no variant \"%s\" that can be used: an ordinary %s stands there" % [id, kind])
		return
	if kind != v.kind:
		if not RandoData.active():
			ModFiles.say("the variant \"%s\" is a %s: an ordinary %s stands there" % [id, v.kind, kind])
		return
	var own := e.own.duplicate()
	if v.has("hp_times"):
		own.hp = mini(e.max_hp * v.hp_times, NUMBERS.hp[1])
	if v.has("xp_times"):
		own.xp = mini(e.xp_award * v.xp_times, NUMBERS.xp[1])
	for k: String in ["hp", "xp", "attack", "speed", "drop", "thunder", "beam", "fire"]:
		if v.has(k):
			own[k] = v[k]
	e.own = own                                # it wins over what the enemy's script sets later on
	if own.has("hp"):
		e.max_hp = own.hp
		e.cur_hp = own.hp
	e.xp_award = e.xp_award
	e.attack_level = e.attack_level
	e.drop_class = e.drop_class
	if own.has("speed") and "walk_hspd" in e:
		e.set("walk_hspd", own.speed)
	e._own_reactions()
	if v.has("pal"):
		e.pal_override = v.pal
		e.apply_mob_palette(v.pal, GameObj.dungeon_scene)
	e.added = EnemyVariant.new()
	e.added.id = id
	for a: Dictionary in v.abilities:
		if a.do == "armour":
			_put_on(e, a)
		else:
			e.added._acts.append(Act.new(a))


## react_sword (GOB_body_collide_pc_sword.gml:8-72): low byte the stances that wound, the next those that clank;
## with the sword upgrade these wound too.
static func _put_on(e: GameObj, a: Dictionary) -> void:
	var clank := 0
	for s: String in STANCES:
		if a[s] != 0:
			clank |= STANCES[s]
	e.react_sword = (15 & ~clank) | (clank << 8) if clank != 0 else 255
	e.added._open = 15 & ~clank


## Its shield does not stop these blows: its armour says that they wound. Without that no thrust from above
## reaches a Stalfos, who always holds the shield towards Link.
func lets_through(bits: int) -> bool:
	return _open & bits != 0


## Its shield or its armour stopped Link's sword (GameObj). A stab clanks on every frame it is in: one blow.
func blocked() -> void:
	_blow = _since_blow > 8
	_since_blow = 0


## A fire of its own is left where it dies, so that the kind's own one (Wosu version 2) does not come as well.
func leaves_fire() -> bool:
	return _acts.any(func(act: Act) -> bool: return act.at == "dies" and act.a.do == "bring" and act.a.flame > 0)


## Each frame, right after the enemy's own tick.
func tick(e: GameObj, player: Player, main: Node) -> void:
	if e.is_queued_for_deletion() or player == null:
		return
	if e.dstate != GameObj.DState.NORMAL:
		_dash = {}
		for act in _acts:
			if act.at == "dies":
				_go_on(act, e, player, main, true)
		return
	_look(e, player)
	var ok := _can_act(e, player)
	var on := ok or _can_act(e, player, true)
	for act in _acts:
		if act.rest > 0:
			act.rest -= 1
		if act.warn > 0 or act.left > 0:
			_go_on(act, e, player, main, on)
		elif _moment(act, e, player, ok) and ok and act.rest == 0 and _may(act, e, player, main):
			if act.at == "every":
				act.count = 0
			act.warn = act.a.flash
			if act.warn == 0:
				_do(act, e, player, main)
		if act.warn > 0:
			e.warn = act.warn + 1
	_move(e, player)


## The enemy's death begins (die_start). Thunder kills a Wosu outside its script, which then leaves nothing
## (Wosu_update.gml).
func died(e: GameObj) -> void:
	var main := e.get_parent()
	if main == null or not main.has_method("spawn_enemy_shot") or main.player == null or _boss_falls(main) \
			or e.get("_by_thunder") == true:
		return
	e.warn = 0
	for act in _acts:
		act.left = 0
		act.warn = 0
		if act.at == "dies":
			_in_time(act)
			act.warn = act.a.flash
			if act.warn == 0:
				_do(act, e, main.player, main)


## An enemy that leaves an item is gone 36 frames after its death (explosion_DURATION1), and its volley with it: all shots
## leave within 32. The gaps give way first, down to the least that an ability can have, then the warning.
static func _in_time(act: Act) -> void:
	var gaps: int = act.a.count - 1 if act.a.do == "shoot" else 0
	if gaps > 0:
		var gap: int = mini(act.a.gap, maxi((32 - act.a.flash) / gaps, BLOCKS.shoot.gap[1]))
		act.a = act.a.merged({"gap": gap, "flash": mini(act.a.flash, 32 - gap * gaps)}, true)


## The end of a boss kills everything round him (Boss_update_end.gml): nothing new may come of it.
static func _boss_falls(main: Node) -> bool:
	for b in main.get_tree().get_nodes_in_group("boss"):
		if b is GameObj and b.dstate != GameObj.DState.NORMAL:
			return true
		var d = b.get("director")
		if d != null and d.death_active():
			return true
	return false


# ------------------------------------------------------------------ when

func _look(e: GameObj, player: Player) -> void:
	var busy := _attacking(e)
	var ground := (e.cs & 4) != 0
	if _hp < 0:                                # the first time: not all of a room at once
		for act in _acts:
			if act.at == "every":
				act.count = (e.update_idx & 3) * (act.every >> 3)
	if e.cur_hp < _hp:
		_hurt = true
	_hp = e.cur_hp
	var over := _hurt and e.stun_timer == 0
	_now = {
		"after_attack": _busy and not busy,
		"wounded": over,
		"landing": ground and _air >= 4,
		"link_jumps": player.ogr == 1 and _link_ogr == 0,
		"blocked": _blow,
	}
	_blow = false
	_since_blow = mini(_since_blow + 1, 255)
	if over:
		_hurt = false
	_busy = busy
	_air = 0 if ground else _air + 1
	_link_ogr = player.ogr


func _moment(act: Act, e: GameObj, player: Player, ok: bool) -> bool:
	var a := act.a
	match act.at:
		"every":
			act.count = mini(act.count + int(ok), act.every)      # it waits until it can
			return act.count == act.every
		"blocked":
			if _now.wounded:
				act.count = 0
			act.count += int(_now.blocked)
			if act.count < a.times:
				return false
			act.count = 0
			return true
		"link_jumps":
			return _now.link_jumps and _dist(e, player) <= act.near
		"link_between":
			var d := _dist(e, player)
			var feet := e.yt + GameObj.gm_dims(e).y - player.yt - player.hh()
			return d >= a.from and d <= a.to and absi(feet) <= 16
	return _now.get(act.at, false)


static func _dist(e: GameObj, player: Player) -> int:
	return absi(e.xl + (GameObj.gm_dims(e).x >> 1) - player.xl - (Player.WW >> 1))


static func _side(e: GameObj, player: Player) -> int:
	return 1 if e.xl + (GameObj.gm_dims(e).x >> 1) < player.xl + (Player.WW >> 1) else -1


## Its own blow, throw or spell goes on
static func _attacking(e: GameObj) -> bool:
	if e is EnemyCaster:
		var c := e as EnemyCaster
		match c.kind:
			EnemyCaster.Kind.MAGO:
				return c.counter > 208             # Mago_update.gml: the flame leaves at 208
			EnemyCaster.Kind.WIZARD:
				return c.counter > 176             # Wizard_update.gml: the wave
		return c.timer > 0
	if e is EnemyFloat:
		var f := e as EnemyFloat
		match f.kind:
			EnemyFloat.Kind.GIRU:
				return f.timer == 0                # Girubokku_update.gml: its eye is shut
			EnemyFloat.Kind.MAU:
				return (f.counter & 63) == 0       # Mau_update.gml: its bullet
		return false
	if e is EnemyWalker:
		var w := e as EnemyWalker
		match w.kind:
			EnemyWalker.Kind.OCTOROK:
				return (w.cs & 4) == 0             # it spits in the air
			EnemyWalker.Kind.GRUNT:
				return w.behavior == 4             # Grunt_udp.gml: the poke
	if e is EnemyJumper and (e as EnemyJumper).kind == EnemyJumper.Kind.FOKKERU:
		return ((e as EnemyJumper).counter & 63) == 0
	if e is EnemyEmplace:
		return (e as EnemyEmplace).sub_state != 0
	var b = e.get("behavior")
	return b != null and int(b) != 0


## Never while it is off the screen, stunned, asleep or not to be seen. With `begun`: may it go on with what it has begun? A
## Mago and a Wizard may while they fade out, on the frames without a picture too (Mago_update.gml: 191 to 160,
## Wizard_update.gml: 127 to 64): the Mago is solid for 16 frames after his spell only, and a warning can have 32.
static func _can_act(e: GameObj, player: Player, begun := false) -> bool:
	if player.dead_flag or e.stun_timer > 0 or e.harmless or not e.can_draw and not (begun and e is EnemyCaster):
		return false
	var d := GameObj.gm_dims(e)
	var x := e.xl + (d.x >> 1)
	var y := e.yt + (d.y >> 1)
	if not GmView.ocs_hv3(GmView.ocs(x, y, d.x, d.y)) or e.collide_solid_grid(x, y) & 1:
		return false                               # the Leever in the ground
	if e is EnemyJumper:
		return (e as EnemyJumper).kind != EnemyJumper.Kind.STALFOS or (e as EnemyJumper).dropped
	if e is EnemyBubble:
		return not (e as EnemyBubble).is_dormant
	if e is EnemyCaster:                           # solid, between fading in and out
		var c := (e as EnemyCaster).counter
		match (e as EnemyCaster).kind:
			EnemyCaster.Kind.MAGO:
				return c >= (160 if begun else 192) and c < 224
			EnemyCaster.Kind.WIZARD:
				return c >= (64 if begun else 128) and c < 192
	return true


# ------------------------------------------------------------------ what

func _may(act: Act, e: GameObj, player: Player, main: Node) -> bool:
	var a := act.a
	match a.do:
		"shoot":
			return _dist(e, player) >= a.far and act.still_out() < a.most
		"burst":
			if not _dash.is_empty() or e.cs & 4 == 0 or e.btm_inst != null or e.hspd_pushback != 0:
				return false
			# one blow after the other; a Moblin winds up for the next throw all the time
			return a.strike == 0 or not _busy or e is EnemyWalker and (e as EnemyWalker).kind == EnemyWalker.Kind.MOBLIN
		"bring":
			return act.still_out() < a.count
		"mend":
			return not _wounded_near(e, a.within, main).is_empty()
	return false


## The warning runs, then the thing itself; a volley shot by shot
func _go_on(act: Act, e: GameObj, player: Player, main: Node, ok: bool) -> void:
	if not ok:                                     # struck, or out of sight: it comes to nothing
		if act.warn > 0:
			e.warn = 0
			act.rest = maxi(act.rest, 32)
		act.warn = 0
		act.left = 0
	elif act.warn > 0:
		act.warn -= 1
		if act.warn == 0:
			_do(act, e, player, main)
	elif act.left > 0:
		act.gap -= 1
		if act.gap <= 0:
			_shoot(act, e, player, main)


func _do(act: Act, e: GameObj, player: Player, main: Node) -> void:
	act.rest = act.a.rest if act.at != "every" else 0
	match act.a.do:
		"shoot":
			act.left = act.a.count
			_shoot(act, e, player, main)
		"burst":
			_burst(act.a, e, player)
		"bring":
			_bring(act, e, main)
		"mend":
			for o: GameObj in _wounded_near(e, act.a.within, main):
				o.cur_hp = mini(o.cur_hp + act.a.hp, o.max_hp)
				o.warn = 32


func _shoot(act: Act, e: GameObj, player: Player, main: Node) -> void:
	var a := act.a
	act.left -= 1
	act.gap = a.gap
	var dirs := [_side(e, player)]
	if a.dir == "both":
		dirs = [-1, 1]
	elif a.dir == "face" and e.get("facing") != null:
		dirs = [1 if int(e.get("facing")) > 0 else -1]
	var size := GameObj.gm_dims(e)
	for dir: int in dirs:
		var x := e.xl + (size.x - 8 if dir > 0 else 0)       # a shot is 8 x 16
		if a.dir == "down":
			x = e.xl + (size.x >> 1) - 4
		var y := _own_height(e, a.shot)
		if a.height != "own":
			y = e.yt + size.y - (32 if a.height == "head" else 16)
		var p: Projectile = main.spawn_enemy_shot(a.shot, x, y, dir, e)
		if p == null:
			return
		act.out.append(p)
		_strengthen(p, a.strength)
		if a.dir == "down":
			p.hspd = 0
			p.vspd = 32
			continue
		match a.shot:                              # as their throwers in the original do it
			"spear":                               # Moblin_update.gml:39-40
				p.hspd = (40 * dir) & 255
				p.vspd = 232
			"boomerang":                           # Goriya_update.gml:10-17
				p.high_attack = a.height == "head"
				p.vspd = 240 if p.high_attack else 0
			"flame1":                              # Mago_update.gml:16-22
				p.hspd = (12 * dir) & 255


static func _strengthen(p: Projectile, strength: int) -> void:
	if strength > 0:
		p.own = p.own.merged({"attack": strength}, true)
		p.attack_level = strength


## Where the kind's own shots leave
static func _own_height(e: GameObj, shot: String) -> int:
	if e is EnemyCaster and (e as EnemyCaster).kind in [EnemyCaster.Kind.MAGO, EnemyCaster.Kind.WIZARD]:
		return e.yt + 16
	return e.yt + (5 if shot == "spear" else 0)


func _bring(act: Act, e: GameObj, main: Node) -> void:
	var a := act.a
	var size := GameObj.gm_dims(e)
	var feet := e.yt + size.y
	var mid := e.xl + (size.x >> 1)
	for i: int in a.count - act.still_out():
		var side := 1 if i & 1 else -1
		if a.flame > 0:                            # one here, more beside it
			var p: Projectile = main.spawn_enemy_shot("flame1", mid - 4 + ((i + 1) >> 1) * 16 * side, feet - 16, 1, e)
			if p == null:
				return
			p.hspd = 0
			p.life = a.flame
			_strengthen(p, a.strength)
			act.out.append(p)
			continue
		var b := HardMode.bring(main, a.what, a.ver, mid - 8, e.yt)
		if b == null:                              # no free slot
			return
		act.out.append(b)
		var d := GameObj.gm_dims(b)
		b.place_px(mid - (d.x >> 1), feet - d.y)
		for n in 8 * ((i >> 1) + 1):               # apart, as far as there is room
			if not _free(b, b.xl + side, side):
				break
			b.place_px(b.xl + side, b.yt)
		if a.hp > 0:
			b.own = b.own.merged({"hp": a.hp}, true)
			b.max_hp = a.hp
			b.cur_hp = a.hp
		b.stun_timer = 24                          # it flashes and hurts nobody yet
		if allowed(a.what, "burst") and not a.what in NO_JUMP:      # BossBot_update_2.gml:35-39
			b.yt -= 1
			b.vspd = 208
			b.hspd = (16 * side) & 255


static func _wounded_near(e: GameObj, within: int, main: Node) -> Array:
	return main.get_tree().get_nodes_in_group("enemies").filter(func(o: Node) -> bool:
		return o is GameObj and o != e and not o is Projectile and o.is_gob1() and not o.is_boss \
			and not o.is_queued_for_deletion() and o.dstate == GameObj.DState.NORMAL and o.cur_hp < o.max_hp \
			and absi(o.xl - e.xl) <= within and absi(o.yt - e.yt) <= within)


# ------------------------------------------------------------------ dash and jump

func _burst(a: Dictionary, e: GameObj, player: Player) -> void:
	var side := _side(e, player)
	_dash = {"dir": -side if a.dir == "away" else side, "hspd": a.hspd, "sub": 0, "left": a.frames, "x": e.xl,
		"jump": a.vspd > 0, "to_link": a.dir == "link", "age": 0}
	if a.vspd > 0:
		e.yt -= 1                                  # off the floor, or its next step lands it again
		e.vspd = (256 - a.vspd) & 255
	if a.strike != 0:
		_strike(e, a.frames, player.down_held())


## Its own script moves it on; what that does sideways does not count while it dashes. A jump goes on to the
## landing: over a pit it has no step of its own.
func _move(e: GameObj, player: Player) -> void:
	if _dash.is_empty():
		return
	var d := _dash
	d.age += 1
	var over: bool = (e.cs & 4) != 0 and d.age > 2 if d.jump else d.left <= 0
	if over or e.stun_timer > 0 or e.hspd_pushback != 0 or d.age > 128 or e.btm_inst != null:
		_dash = {}
		return
	if d.jump:                                     # its own script may know no ceiling, for it never jumps
		e.go_vspd_update1()
	e.xl = d.x
	if d.left > 0:
		d.left -= 1
		d.sub += d.hspd
		for i: int in d.sub >> 4:
			if d.to_link and (player.xl - e.xl) * d.dir <= 16 or not _free(e, e.xl + d.dir, d.dir) \
					or not _floor_ahead(e, e.xl + d.dir, d.dir, d.jump, player):
				d.left = 0
				break
			e.xl += d.dir
		d.sub &= 15
	d.x = e.xl
	if e.drawn_at == Vector2.INF:
		e.position = Vector2(e.xl, e.yt)


## Nothing solid in front of its body at x
static func _free(e: GameObj, x: int, dir: int) -> bool:
	var size := GameObj.gm_dims(e)
	var edge := x + size.x - 1 if dir > 0 else x
	if edge < 0 or edge >= e.solid_w << 3:
		return false
	for y in range(e.yt, e.yt + size.y, 8):
		if e.inst_collide_solid_type(edge, y) & 1:
			return false
	return (e.inst_collide_solid_type(edge, e.yt + size.y - 1) & 1) == 0


## A dash stays on its floor; under a jump there has to be one, before any liquid or spikes.
static func _floor_ahead(e: GameObj, x: int, dir: int, jump: bool, player: Player) -> bool:
	var size := GameObj.gm_dims(e)
	var edge := x + size.x - 1 if dir > 0 else x
	var y := e.yt + size.y
	if not jump:
		return (e.inst_collide_solid_type(edge, y + 7) & 3) != 0       # a Wosu lopes up to 3 px above it
	for r in range(maxi(y, 0) >> 3, e.solid_h):
		var i := r * e.solid_w + (edge >> 3)
		if e.solid[i] & 3:
			return true
		if i < player.liquid.size() and player.liquid[i] != 0 or i < player.spike.size() and player.spike[i] != 0:
			return false
	return false


## Its own blow or throw, wound up in `n` frames
static func _strike(e: GameObj, n: int, low: bool) -> void:
	if e is EnemyWalker:
		var w := e as EnemyWalker
		if w.irkn_brain:
			w.behavior = EnemyWalker.BVR_DRWL if low else EnemyWalker.BVR_DRWH
		elif w.kind == EnemyWalker.Kind.MOBLIN or w.throw_kind == "boomerang":
			w.behavior = 1 if low else 3
		elif w.melee_axe:
			w.behavior = 1
		elif w.duel_brain:
			w.behavior = 4 if low and w.ver == 1 else 1
		else:
			return
	elif e is EnemyJumper and (e as EnemyJumper).kind == EnemyJumper.Kind.STALFOS:
		(e as EnemyJumper).behavior = 1
	elif e is EnemyJumper and (e as EnemyJumper).kind == EnemyJumper.Kind.FOKKA:
		(e as EnemyJumper).behavior = 2 if low else 1
	elif e is EnemyGround and (e as EnemyGround).kind == EnemyGround.Kind.STALLAKK:
		(e as EnemyGround).sub_state = 3
	elif not e is EnemyCaster:
		return
	e.set("timer", n)
