class_name Balance
## data/balance.json: numbers of the game that an adventure may want to have otherwise. As it is built in, it says
## what the original says; the constants in the code stay the fallback for what is missing or no number.
##
##   levels    experience for the next level: 9 numbers each, from level 1, from level 2 ...
##   spells    magic for each spell at magic level 1 ... 9
##   start     what Link has when a new game begins
##   bags      experience in the ten kinds of bags
##   jars      containers that the four kinds of jars fill, 0 = all
##   drain     experience lost by the touch of the three kinds of draining enemies
##   enemies   {"IrKnA": {"2": {"hp": 30, "xp": 90, "attack": 5}}}: by object and version, over everything that the
##             tables and the code say (GameObj.own). Built in there is nothing.
##
## An enemy: hp, xp, attack (strength 0-15, combat.json "enemy_damage"), sword, beam, fire (true, false), thunder
## (0 nothing, 1 kills, 2 takes 50, 3 takes 2), drop (0 nothing, 1 small, 2 large), colour (ORG, RED, BLU, PUR), speed.

const FILE := "res://data/balance.json"
const LEVELS := ["attack", "magic", "life"]
const SPELLS := ["SHIELD", "JUMP", "LIFE", "FAIRY", "FIRE", "REFLECT", "ENIGMA", "THUNDER"]   # by bit
const SKILLS := ["DOWN", "UP"]                 # by bit
const COLOURS := ["ORG", "RED", "BLU", "PUR"]
## The most that the game can show or count
const MOST := {"hp": 960, "xp": 9999, "attack": 15, "thunder": 3, "drop": 2, "speed": 64}
const LEAST := {"hp": 1}
## What does nothing for a kind, or would break it: its script never asks for it. It is not offered on the page of
## values, and a file written by hand cannot switch it on.
const NO_EFFECT := {
	# nothing can hurt or reach them (Blooby_update.gml, Eyenocc_update.gml), so they must not "die" of a shot either
	"Blooby": ["hp", "xp", "attack", "drop", "sword", "beam", "fire", "thunder", "speed", "colour"],
	"Eyenocc": ["hp", "xp", "attack", "drop", "sword", "beam", "fire", "thunder", "speed"],
	"WizaA": ["sword", "beam", "fire"],            # only his own spell and thunder reach him
	"GlzmA": ["hp", "sword", "beam", "fire"],      # any thunder ends in his death
	"GeruB": ["sword", "beam", "fire"],
	"Balshot01": ["attack", "beam", "fire"],
	# these push, or hurt by a number in their own scripts
	"SmasherTrap01": ["attack"], "SwchB": ["attack"], "PushableRefresher": ["attack"],
	"Challenge_IntermittentPlatformSequence": ["attack"],
	"BoBoA": ["hp", "xp", "drop"],                 # bursts after more than 8 of any health, and nobody is paid for it
	"FaBlA": ["hp", "xp", "drop", "beam", "fire", "thunder"],
	"Wheep": ["speed"],                            # hovers
}

static var _d := {}
static var _read := false


static func forget() -> void:
	_read = false
	_d = {}


static func _at(keys: Array) -> Variant:
	if not _read:
		_read = true
		var j = JSON.parse_string(ModFiles.text(FILE))
		_d = j if j is Dictionary else {}
	var v = _d
	for k in keys:
		if v is Dictionary and v.has(k):
			v = v[k]
		elif v is Array and k is int and k >= 0 and k < v.size():
			v = v[k]
		else:
			return null
	return v


static func number(keys: Array, otherwise: int, least: int, most: int) -> int:
	var v = _at(keys)
	return clampi(int(v), least, most) if v is float or v is int else otherwise


## Player.dg_xp_next, whose first column is not used
static func level_costs(original: Array) -> Array:
	var out := []
	for s in original.size():
		var row: Array = original[s].duplicate()
		for i in range(1, row.size()):
			row[i] = number(["levels", LEVELS[s], i - 1], int(row[i]), 1, 9999)
		out.append(row)
	return out


static func spell_cost(bit_num: int, level_mag: int, original: int) -> int:
	if bit_num < 1 or bit_num > SPELLS.size():
		return original
	return number(["spells", SPELLS[bit_num - 1], clampi(level_mag, 1, 9) - 1], original, 0, 288)


static func start(what: String, otherwise: int, least: int, most: int) -> int:
	return number(["start", what], otherwise, least, most)


static func _names(what: String) -> Array:
	var v = _at(["start", what])
	return v if v is Array else []


static func start_bits(what: String, names: Array) -> int:
	var out := 0
	for i in names.size():
		if names[i] in _names(what):
			out |= 1 << i
	return out


## Items by their name in items.json without the "_" in front: "CANDLE", "SWORD" ...
static func start_items() -> int:
	var want := _names("items")
	if want.is_empty():
		return 0
	var out := 0
	var all: Dictionary = JSON.parse_string(ModFiles.text("res://data/items.json"))
	for i: Dictionary in all.values():
		if i.get("bit") != null and str(i.type).trim_prefix("_") in want:
			out |= int(i.bit)
	return out


## What a new save file begins with, over the original's values in `data` (SaveGame._new_file)
static func new_file(data: Dictionary) -> void:
	for e in [["atk", "attack"], ["mag", "magic"], ["lif", "life"]]:
		data[e[0]] = start(e[1], data[e[0]], 1, 9)
	for e in [["hp", "hearts"], ["mp", "bottles"]]:
		var n := start(e[1], int(data["cont_pieces_" + e[0]]) / 3, 1, 9)
		data["cont_pieces_" + e[0]] = n * 3
		data[e[0] + "_max"] = n * 32
		data[e[0]] = n * 32
	data.lives = start("lives", data.lives, 1, 99)
	data.xp = start("xp", data.xp, 0, 9999)
	data.items = int(data.items) | start_items()
	data.spells = int(data.spells) | start_bits("spells", SPELLS)
	data.skills = int(data.skills) | start_bits("skills", SKILLS)


## What this adventure says about `obj` in version `ver`; only what the game can use
static func of(obj: String, ver: int) -> Dictionary:
	var v = _at(["enemies", obj, str(ver)])
	var out := {}
	if v is Dictionary:
		for k: String in v:
			if k in NO_EFFECT.get(obj, []):
				continue
			if MOST.has(k):
				if v[k] is float or v[k] is int:
					out[k] = clampi(int(v[k]), LEAST.get(k, 0), MOST[k])
			elif k in ["sword", "beam", "fire"]:
				if v[k] is bool:
					out[k] = v[k]
			elif k == "colour" and v[k] in COLOURS:
				out[k] = v[k]
	return out


## One of these numbers, for what is no GameObj
static func value(obj: String, ver: int, what: String, original: int) -> int:
	return int(of(obj, ver).get(what, original))
