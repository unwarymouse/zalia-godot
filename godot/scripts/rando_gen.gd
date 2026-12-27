class_name RandoGen
extends RefCounted
## The randomizer CORE-ITEMS generator (RANDOMIZER_PLAN R3, task #201).
## Hand-ported from Rando_generate.gml + the randomize_items family +
## set_data_1a/place_keys/set_loc_num_options/sweeps (all leader-read,
## sessions 37-37b; file:line cited per function). The world graph
## (is_qual_location + predicates) lives in the GENERATED rando_qual.gd;
## this class is the `g` those functions receive.
##
## A seed builds the world the original game (1.7.12.0) builds from it: the dice
## are GM's engine stream (GmEngineRng), every stage starts it again with the
## seed, and the order of rolls and of the lists they pick from is GM's. The
## script arguments GM works out from right to left matter for that order.
##
## Milestone scope: items + PBags + keys + spells placement w/ the solver,
## level costs + XP jitters. NOT here (later milestones): enemies/palettes/
## biomes/scenes/tilesets/town/dungeon shuffles (R4/R5), hint generation
## (R6 — hints_enabled stays false), spell costs (units-gated),
## Rando_randomize_items_2 (DEAD CODE — zero callers in the build).

# ---------------------------------------------------------------- settings
# (Rando_randomize_file.gml:29-59 intake; presence model per R1)
var item_locations_on := 1        # _Randomize_Item_Locations
var include_pbag := 1             # _Randomize_PBAG_Locations
var key_locations_on := 1         # _Randomize_Key_Locations
var spell_locations_on := 1       # _Randomize_Spell_Locations
var skill_locations_on := 0       # GM NO-OP toggle (generate:839-841)
var town_locations_on := 0        # R5
var dungeon_locations_on := 0     # R5
var dungeon_boss_on := 0          # R5
var level_costs_on := 1           # _Randomize_Level_Cost
var xp_on := 1                    # _Randomize_XP
var darkroom_difficulty := 0      # _DarkRoom_Difficulty
var limit_obscure := 0            # _LimitObscure
# R6b hints (Rando_randomize_file:31-32): npc_hints = ItemLocations_NPC_GIVE_
# HINTS, zelda_hint = ItemLocations_ZELDA_HINT (0 off / 1 FLUTE / 2 ALLKEY /
# 3 JUMP TOWN). hints_enabled mirrors GM's RandoHints_enabled latch
# (Rando_generate:973 = the OR). NOTE: generation runs whenever item rando is
# on regardless of these (GM ditto) — the RUNTIME gates control visibility.
var npc_hints := 0                # _Item_Location_Hint
var zelda_hint := 0               # _Zelda_Hint
var hints_enabled := false        # npc_hints || zelda_hint
var rauru_pass_ver := 3           # global.Rando_RauruPass_VER (g_Create:139)
# R4 stat randomizers (task #203)
var enemy_method := 0             # _Randomize_Enemy_Method (1 spawn / 2 type)
var enemy_difficulty := 1         # _Randomize_Enemy_Difficulty (clamp 1..4,
                                  # RandoEnemy_difficulty_MAX; randomize_file:39)
var palette_on := 0               # _Randomize_Palette (rows generate
                                  # regardless — GM :1-8; runtime gates)
var enemy_spawners_on := 0        # _Randomize_Enemy_Spawner
var enemy_hp_on := 0              # _Randomize_Enemy_HP
var enemy_damage_on := 0          # _Randomize_Enemy_Damage
var spell_costs_on := 0           # _Randomize_Spell_Cost
var dungeon_tileset_on := 0       # _Randomize_Dungeon_Tileset_ (R5 S3;
                                  # randomize_file:54 — note the trailing _)
var overworld_biome_on := 0       # _Randomize_Overworld_Biome
                                  # (randomize_file:52; GM has no UI row —
                                  # port row added by ruling, task #224)
var scenes_on := 0                # _Randomize_Scene (randomize_file:51;
                                  # GM has no UI row — port row added by
                                  # ruling, task #224)


## Rando_randomize_file.gml:29-59 — map a `_Save_File_Settings` snapshot onto
## the generator fields (the R6 register lane + the debug lanes both feed
## this). Missing keys read 0 like GM's val().
func apply_settings(s: Dictionary) -> void:
	limit_obscure = int(s.get("_LimitObscure", 0))
	darkroom_difficulty = int(s.get("_DarkRoom_Difficulty", 0))
	npc_hints = int(s.get("_Item_Location_Hint", 0))
	zelda_hint = int(s.get("_Zelda_Hint", 0))
	hints_enabled = npc_hints != 0 or zelda_hint != 0
	item_locations_on = int(s.get("_Randomize_Item_Locations", 0))
	include_pbag = int(s.get("_Randomize_PBAG_Locations", 0))
	key_locations_on = int(s.get("_Randomize_Key_Locations", 0))
	skill_locations_on = int(s.get("_Randomize_Skill_Locations", 0))
	spell_locations_on = int(s.get("_Randomize_Spell_Locations", 0))
	spell_costs_on = int(s.get("_Randomize_Spell_Cost", 0))
	enemy_difficulty = clampi(int(s.get("_Randomize_Enemy_Difficulty", 1)), 1, 4)
	enemy_method = int(s.get("_Randomize_Enemy_Method", 0))
	palette_on = int(s.get("_Randomize_Palette", 0))
	enemy_spawners_on = int(s.get("_Randomize_Enemy_Spawner", 0))
	enemy_hp_on = int(s.get("_Randomize_Enemy_HP", 0))
	enemy_damage_on = int(s.get("_Randomize_Enemy_Damage", 0))
	level_costs_on = int(s.get("_Randomize_Level_Cost", 0))
	xp_on = int(s.get("_Randomize_XP", 0))
	town_locations_on = int(s.get("_Randomize_Town_Locations", 0))
	dungeon_locations_on = int(s.get("_Randomize_Dungeon_Locations", 0))
	dungeon_boss_on = int(s.get("_Randomize_Dungeon_Boss", 0))
	dungeon_tileset_on = int(s.get("_Randomize_Dungeon_Tileset_", 0))
	overworld_biome_on = int(s.get("_Randomize_Overworld_Biome", 0))
	scenes_on = int(s.get("_Randomize_Scene", 0))


## The `--rando-gen` session settings: every generator-supported toggle ON
## (matches what generate() actually produces) so the GM-exact load gates
## fire for debug seeds without touching the slot save.
static func debug_lane_settings() -> Dictionary:
	return {"_Randomize_Item_Locations": 1, "_Randomize_PBAG_Locations": 1,
		"_Randomize_Key_Locations": 1, "_Randomize_Spell_Locations": 1,
		"_Randomize_Level_Cost": 1, "_Randomize_XP": 1,
		"_Randomize_Spell_Cost": 1, "_Randomize_Enemy_Method": 1,
		"_Randomize_Enemy_Difficulty": 4, "_Randomize_Enemy_Spawner": 1,
		"_Randomize_Enemy_ENIGMA": 1, "_Randomize_Enemy_HP": 1,
		"_Randomize_Enemy_Damage": 1,
		"_Item_Location_Hint": 1,   # R6b: '?' NPCs + hint dialogue live in
		                            # debug seeds (_Zelda_Hint stays 0 — the
		                            # probe's zelda-absent pin reads this)
		"_Randomize_Palette": 1,    # R4f: recoloured scenes in debug seeds
		"_Randomize_Dungeon_Tileset_": 1,  # R5 S3: shuffled dungeon graphics
		"_Randomize_Dungeon_Locations": 1, # R5 S4a: palace<->OW-hole shuffle
		"_Randomize_Dungeon_Boss": 1,      # R5 S4b: boss-arena shuffle
		"_Randomize_Town_Locations": 1,    # R5 S5: town<->OW-location shuffle
		"_Randomize_Overworld_Biome": 1}   # R5 S6: OW biome tsrc swap (dev lane)

# ---------------------------------------------------------------- state
var quest_num := 1
var seed_val := 0
var required_spell := 0           # written by the qual switch, GM-verbatim
var sd_map := {}                  # dm_save_data — the overlay being built
var tileset_map := {}             # dm_save_data_dungeon_tileset (R5 S3 —
                                  # its OWN sidecar, Rando_randomize_file:84-87)
var locations := {}               # dm_LOCATIONS (string keys, GM row names)
var spoiler: Array[String] = []   # the _Rando_Spoiler.txt lines (sdm)

var loc_nums: Array = []          # dl_location_NUMS
var item_loc_nums: Array = []     # dl_item_location_NUMS
var pbag_loc_nums: Array = []     # dl_pbag_location_NUMS
var key_loc_nums: Array = []      # dl_key_location_NUMS
var spell_loc_nums: Array = []    # dl_spell_location_NUMS
var safe_loc_nums: Array = []     # dl_SAFE_LOCATION_NUMS

var items_placed: Array = []      # dl_items_placed
var keys_placed: Array = []       # dl_keys_placed
var spells_placed: Array = []     # dl_spells_placed
var skills_placed: Array = []     # dl_skills_placed
var vanilla_items: Array = []     # dl_ITEMS (resolution pass)
var vanilla_pbags: Array = []     # dl_PBAGS
var vanilla_keys: Array = []      # dl_KEYS
var item_ver := {}                # vanilla id -> spawn VER (dm_spawn _Version)
var dungeon_key_counts := {}      # _Dungeon<NN>_Key_Count (port-derived)

var spells_list: Array = []       # dl_SPELLS
var towns_list: Array = []        # dl_TOWN_NAMES
var skills_list: Array = ["_STABDOWN", "_STABUP"]   # dl_SKILLS
var prog_spells: Array = []       # dl_prog_spells
var seq_spells: Array = []        # dl_spell_sequence_spells
var seq_strings := {}             # "_Spell_SequenceNN" -> 2-hex id string

var pool_a: Array = []            # dl_ItemPool_A (progression)
var pool_c: Array = []            # dl_ItemPool_C (shuffled rest)
var prog1: Array = []             # dl_prog1
var remaining_keys: Array = []    # dl_remaining_keys
var locations_remaining: Array = []
var qualified_locations: Array = []
var qualified_locations_old: Array = []
var qualified_locations_new: Array = []
var loc_num_options: Array = []
var locnum_gave_prog: Array = []  # dl_locnum_that_gave_prog
var spell_quest_town := {}        # dm_spell_quest (<item>_Town_Name)

var placement_num := 0
var allkey_loc_num := 0           # CONTROL_ALLKEY = 2 (randomize_items:6)
var flute_loc_num := 0
var falling_key_loc_num := -1
var falling_key_loc_id := "undefined"
var falling_key_item := "undefined"
var falling_key_placed := 0
var placements_log: Array = []    # [loc_num, item_id] pairs (spoiler/walks)

# R6b hint machinery (Rando_prepare_hints.gml + set_data_1a:142-213 +
# Rando_generate_hints.gml — the VER-2 model; the VER-1 block is dead,
# g_Create:104 sets RandoHints_VER = 2)
var hint_loc_nums_shuffled: Array = []   # dl_hint_loc_nums_shuffled
var hint_items: Array = []               # dl_hint_items (22 ids)
const BOSS_NAMES := ["HORSEHEAD", "HELMETHEAD", "REBONACK", "CAROCK",
	"GOOMA", "BARBA"]                    # prepare_hints:2-3
static var _hint_db := {}                # data/rando_hints.json (lazy)

static func hint_db() -> Dictionary:
	if _hint_db.is_empty():
		_hint_db = SceneLoader.load_json("res://data/rando_hints.json")
	return _hint_db

## GM string_letters(): keep A-Za-z only ("_KEY0603" -> "KEY").
static func gml_string_letters(s: String) -> String:
	var out := ""
	for ch in s:
		if (ch >= "A" and ch <= "Z") or (ch >= "a" and ch <= "z"):
			out += ch
	return out

const CONTAINER_METHOD := 3       # randomize_items:5 (hardcoded)
const CONT_MIN := 3               # f.CONT_MIN_HP/MP (port Player 9-piece min)
const CONT_MAX := 9               # f.CONT_MAX (27 pieces / 3 per container)
const PIECES_PER := 3             # f.CONT_PIECE_PER_HP/MP

## dm_ITEM object -> item type (g_Create:1310-1600 authored block, extracted
## session 37b vs objects_order.txt; ItmA0=_CANDLE verified separately).
const ITEM_TYPES := {
	"ItmA0": "_CANDLE", "ItmA1": "_GLOVE", "ItmA2": "_RAFT",
	"ItmA3": "_BOOTS", "ItmA4": "_FLUTE", "ItmA5": "_CROSS",
	"ItmA6": "_HAMMER", "ItmA7": "_SWORD", "ItmA8": "_RFAIRY",
	"ItmA9": "_BRACELET", "ItmAA": "_BOOK", "ItmAB": "_MEAT",
	"ItmAC": "_PENDANT", "ItmAD": "_MASK", "ItmAE": "_SHIELD",
	"ItmAF": "_RING", "ItmK6": "_ALLKEY", "ItmK7": "_FEATHER",
	"ItmKB": "_MELODY", "ItmK8": "_MAP1", "ItmK9": "_MAP2",
	"ItmB0": "_HEART", "ItmB1": "_MAGIC", "ItmC0": "_TROPHY",
	"ItmC1": "_NOTE", "ItmC2": "_MIRROR", "ItmC3": "_FLOWER",
	"ItmC4": "_CHILD", "ItmC5": "_BOTTLE", "ItmS0": "_SPELL",
	"ItmD0": "_KEY", "ItmE0": "_JAR", "ItmF0": "_PBAG",
	"ItmG0": "_1UP", "ItmH0": "_TRIFORCE",
}

## _Dungeon_Num per palace (cited from can_reach_CrystalHolder's own
## authored defaults, Parapa..ThreeEye = 1..6; Great = 7 per generate:432).
const DUNGEON_NUMS := {
	"_Parapa_Palace": 1, "_Midoro_Palace": 2, "_Island_Palace": 3,
	"_Maze_Island_Palace": 4, "_Palace_On_The_Sea": 5,
	"_Three_Eye_Rock_Palace": 6, "_Great_Palace": 7,
}
const PALACE_DUNGEON := {"PalcA": 1, "PalcB": 2, "PalcC": 3, "PalcD": 4,
	"PalcE": 5, "PalcF": 6, "PalcG": 7}

## g.dm_Spell hex-id -> name (dl_SPELLS order, Rando_generate:37-44; bits
## per the port SEQ tables / g_Create dl_Spell_STR).
const SPELL_BY_HEX := {"01": "_PROTECT", "02": "_JUMP", "04": "_HEAL",
	"08": "_FAIRY", "10": "_FIRE", "20": "_REFLECT", "40": "_ENIGMA",
	"80": "_THUNDER"}

# ---------------------------------------------------------------- PRNG
# GM's own engine stream (core/gm_engine_rng.gd), roll for roll: a seed of the
# original game builds the same world here.
func _srand(s: int) -> void:
	GmEngineRng.set_seed(s)

## GM irandom(n): inclusive 0..n
func _irandom(n: int) -> int:
	return GmEngineRng.irandom(n)

func _irandom_range(a: int, b: int) -> int:
	return GmEngineRng.irandom_range(a, b)

func _choose(arr: Array):
	return GmEngineRng.choose(arr)

func _shuffle(arr: Array) -> void:
	GmEngineRng.shuffle(arr)

# ------------------------------------------------- qual-support helpers (g.*)
## GM 1.4 round() = BANKER'S rounding (half to even) — Godot's roundi is
## half-away-from-zero, which shifts every *.5 jitter bound (e.g. GM
## round(2.5) = 2, round(1.5) = 2). Used by every ±N% jitter envelope.
static func _gm_round(x: float) -> int:
	var f := floorf(x)
	var frac := x - f
	if absf(frac - 0.5) < 0.000001:
		var lo := int(f)
		return lo if lo % 2 == 0 else lo + 1
	return roundi(x)


static func hex2(n: int) -> String:
	return "%02X" % n

func sd(key: String, def = 0):
	return sd_map.get(key, def)

func quests(key: String):
	return seq_strings.get(key)          # null when absent (is_undefined)

func spell_map(key: String):
	if key.ends_with("_Name"):
		return SPELL_BY_HEX.get(key.substr(0, key.length() - 5))
	return null

func dungeon_num(key: String, def = 0):
	if key.begins_with("_Dungeon_Num"):
		return DUNGEON_NUMS.get(key.substr(12), def)
	return def

func gml_val(x, def = 0):
	return def if x == null else x

## GM 1-based string helpers (str_hex/string_copy family)
func gml_string_copy(s: String, start1: int, count: int) -> String:
	return s.substr(start1 - 1, count)

func gml_string_pos(needle: String, hay: String) -> int:
	return hay.find(needle) + 1

func gml_string_length(s: String) -> int:
	return s.length()

## Rando_is_attainable.gml: OR over the four placed lists
func is_attainable(ids: Array) -> int:
	for id in ids:
		if items_placed.has(id) or spells_placed.has(id) \
				or skills_placed.has(id) or keys_placed.has(id):
			return 1
	return 0

## Rando_are_attainable.gml: AND version
func are_attainable(ids: Array) -> int:
	for id in ids:
		if not (items_placed.has(id) or spells_placed.has(id)
				or skills_placed.has(id) or keys_placed.has(id)):
			return 0
	return 1

## Rando_attainable_key_count.gml — counts attainable _KEY<NN><idx>
func attainable_key_count(dnum: int) -> int:
	var count := 0
	var total := int(dungeon_key_counts.get(dnum, 0))
	for i in range(1, total + 1):
		if is_attainable(["_KEY%s%s" % [hex2(dnum), hex2(i)]]):
			count += 1
	return count

func sdm(s: String) -> void:
	spoiler.append(s)

func set_sd(key: String, v) -> void:
	sd_map[key] = v

# ------------------------------------------------------- location DB build
## Rando_add_location.gml + init_location_data (data = rando_locations.json,
## R2) + the tail resolution pass (:1509-1584) vs spawns.json.
## The spawn rows of every room, in the order GM registers them: init_data_spawn walks
## the areas in this order and each area's rooms by number. Rooms sharing a tile share
## its rows; a room with rows of its own keeps those, also when its own list is empty.
const SPAWN_AREAS := ["WestA", "EastA", "DthMt", "MazIs", "PalcA", "PalcB", "PalcC", "PalcD",
	"PalcE", "PalcF", "PalcG", "PalcH", "TownA", "TownB"]

static func room_rows(spawn_db: Dictionary) -> Dictionary:
	var by := {}
	var tiles_db: Dictionary = spawn_db.get("tiles", {})
	for rmn in spawn_db.get("rooms", {}):
		var row: Dictionary = spawn_db["rooms"][rmn]
		by[rmn] = row["spawns"] if row.has("spawns") else tiles_db.get(
			str(row.get("tile", "")), {}).get("spawns", [])
	for k in tiles_db:
		var rmn2 := str(tiles_db[k].get("room", ""))
		if rmn2 != "" and not by.has(rmn2):
			by[rmn2] = tiles_db[k].get("spawns", [])
	var names := by.keys()
	names.sort_custom(func(a, b): return _room_rank(str(a)) < _room_rank(str(b)))
	var out := {}
	for rmn in names:
		out[rmn] = by[rmn]
	return out


static func _room_rank(rm: String) -> int:
	var at := SPAWN_AREAS.find(rm.substr(1, 5))
	return ((SPAWN_AREAS.size() if at < 0 else at) << 8) + rm.substr(7).hex_to_int()


## GM's name of every item spawn, spawn datakey -> id (data_spawn.gml:43-126): heart and
## magic pieces count on from container 4, three to a container; keys count per dungeon;
## pbags, jars and dolls count through the game; the rest exist once.
func _item_ids(rows: Dictionary) -> Dictionary:
	var ids := {}
	var seen := {}
	for rm in rows:
		var i := 0
		for srow in rows[rm]:
			if RandoData.spawn_class(srow) != "PRIO":
				continue
			var dk := "%s_PRIO%02X" % [rm, i]
			i += 1
			var t: String = ITEM_TYPES.get(str(srow.get("obj", "")), "")
			if t == "":
				continue
			var per := t
			if t == "_KEY":
				per += hex2(int(PALACE_DUNGEON.get(str(rm).substr(1, 5), 0)))
			var n := int(seen.get(per, 0))
			seen[per] = n + 1
			match t:
				"_HEART", "_MAGIC":
					ids[dk] = "%s%02X%02X" % [t, 4 + n / 3, 1 + n % 3]
				"_KEY", "_1UP", "_PBAG", "_JAR":
					ids[dk] = per + hex2(n + 1)
				_:
					ids[dk] = t
	return ids


func build_locations(spawn_db: Dictionary) -> void:
	var raw = SceneLoader.load_json("res://data/rando_locations.json")
	assert(not raw.is_empty(), "rando_locations.json missing")
	var per_dungeon_keys := {}
	for row in raw.get("locations", []):
		var cond = row.get("cond")
		if cond == "quest2" and quest_num != 2 or cond == "quest1" and quest_num != 1:
			continue
		if cond == "bottle_quest2":      # INCLUDE_BOTTLE_LOCATION = 0
			continue                     # (Rando_generate:96, never set)
		var n := loc_nums.size() + 1     # add_location:14 sequential
		loc_nums.append(n)
		var rm := str(row.rm)
		var t := str(row.type)
		var h := hex2(n)
		locations[h + "_Rm_Name"] = rm
		locations[h + "_Rm_Location_Num"] = int(row.slot)
		locations[h + "_Location_ID"] = rm + hex2(int(row.slot))
		locations[h + "_Category"] = str(row.cat)
		locations[h + "_Obscure"] = int(row.obscure)
		locations[h + "_Description"] = str(row.desc)
		locations[h + "_Item_Type"] = t
		locations[h + "_Rm_Item_Type_Num"] = int(row.type_num)
		locations[h + "_ALLKEY_Rating"] = int(row.get("allkey_rating", 0))
		# hint texts (init_location_data authored rows; conds = "only while
		# that shuffle is OFF" wrappers — sequential renumber matches GM's
		# add-only-when-passing `_Hint<++n>` writes)
		var hj := 0
		for hpair in row.get("hints", []):
			var hcond = hpair[1]
			if hcond == "no_town_rando" and town_locations_on: continue
			if hcond == "no_dungeon_loc_rando" and dungeon_locations_on: continue
			if hcond == "no_dungeon_boss_rando" and dungeon_boss_on: continue
			hj += 1
			locations[h + "_Hint" + hex2(hj)] = str(hpair[0])
		match t:
			"_PBAG":
				pbag_loc_nums.append(n)
				if int(row.safe) and include_pbag:
					safe_loc_nums.append(n)
			"_KEY":
				key_loc_nums.append(n)
				var dnum := int(PALACE_DUNGEON.get(rm.substr(1, 5), 0))
				per_dungeon_keys[dnum] = int(per_dungeon_keys.get(dnum, 0)) + 1
				var kid := "_KEY%s%s" % [hex2(dnum), hex2(per_dungeon_keys[dnum])]
				locations[h + "_Key_ID"] = kid
				locations[kid + "_Location_Num"] = n
				if row.get("falling_key"):
					falling_key_item = kid
				if int(row.safe) and key_locations_on:
					safe_loc_nums.append(n)
			"_Spell":
				spell_loc_nums.append(n)
				# town from the authored desc "_Spell_Location_<Town>"
				# (init_location_data:1496-1507)
				var town := str(row.desc).replace("_Spell_Location", "")
				locations[town + "_Spell_Location_Num"] = n
			_:
				if t == "_ALLKEY":
					locations["_ALLKEY_Location_Num"] = n
				item_loc_nums.append(n)
				if int(row.safe) and item_locations_on:
					safe_loc_nums.append(n)
	dungeon_key_counts = per_dungeon_keys
	# per-dungeon key totals -> the overlay (the port's own extra rows for
	# the pause hold-Y keys view; GM reads the same values from its data-load
	# census dm_spawn[_Dungeon<N>_Key_Count], data_spawn.gml:85+)
	for d in dungeon_key_counts:
		set_sd("_Dungeon" + hex2(int(d)) + "_Key_Count",
			int(dungeon_key_counts[d]))
	# counts -> the overlay (init_location_data:1509-1518)
	set_sd("_Total_Location_Count", loc_nums.size())
	set_sd("_Item_Location_Count", item_loc_nums.size())
	set_sd("_PBAG_Location_Count", pbag_loc_nums.size())
	set_sd("_Spell_Location_Count", spell_loc_nums.size())
	set_sd("_Key_Location_Count", key_loc_nums.size())
	# FallingKey anchors (randomize_items:27-28)
	falling_key_loc_num = int(gml_val(locations.get(falling_key_item + "_Location_Num"), -1))
	falling_key_loc_id = str(gml_val(locations.get(hex2(falling_key_loc_num) + "_Location_ID"), "undefined"))
	# spawn-datakey resolution (init_location_data:1524-1580): the Nth spawn
	# of the location's item TYPE among the room's authored rows. The port's
	# per-room rows live in spawns.json (tiles keyed by FILE w/ "room", plus
	# the rooms branch) — collect rows per ROOM in authored order.
	# room -> its tile's authored rows: rooms sharing a tile share spawn rows
	# (the port collapse; main.gd "the room's spawn list lives on its owner
	# tile"). GM's resolution walks the PRIO grid only (get_spawn_datakey
	# (rm, "_PRIO", j), init_location_data:1546-1549) — index = PRIO ordinal,
	# the same convention main's R1 runtime hook composes.
	var rows_by_room := room_rows(spawn_db)
	var spawn_ids := _item_ids(rows_by_room)
	for n in loc_nums:
		if spell_loc_nums.has(n):
			continue                     # :1530-1532 spells skip
		var h := hex2(int(n))
		var rm := str(locations[h + "_Rm_Name"])
		var t := str(locations[h + "_Item_Type"])
		var want := int(locations[h + "_Rm_Item_Type_Num"])
		# the port's room namespace mixes padded/unpadded hex ("_DthMt_00"
		# vs "_PalcA_1"); the DB literals are GM-authored. Resolve to the
		# PORT-CANONICAL key and emit the dk in THAT form — it must equal
		# the runtime hook's current_room-composed dk (main populate).
		if not rows_by_room.has(rm):
			var re := RegEx.create_from_string("^(_[A-Za-z]+_)0*([0-9A-F]+)$")
			var m := re.search(rm)
			if m != null and rows_by_room.has(m.get_string(1) + m.get_string(2)):
				rm = m.get_string(1) + m.get_string(2)
		var seen := 0
		var prio_i := 0
		for srow in rows_by_room.get(rm, []):
			if RandoData.spawn_class(srow) != "PRIO":
				continue
			var dk := "%s_PRIO%02X" % [rm, prio_i]
			prio_i += 1
			var st: String = ITEM_TYPES.get(str(srow.get("obj", "")), "")
			if st != t:
				continue
			seen += 1
			if seen == want:
				locations[h + "_Spawn_Datakey"] = dk
				var vid := str(spawn_ids[dk])
				locations[h + "_Item_ID"] = vid
				# the spawn's VER (GM dm_spawn `<id>_Version`) — the pbag
				# XP-average pricing arm reads it here; the overlay row is
				# the METAMORPHOSIS lane's runtime source (port dialect —
				# GM reads dm_spawn natively, the port ships it in-overlay)
				item_ver[vid] = int(srow.get("ver", 1))
				set_sd(vid + "_Version", item_ver[vid])
				if item_loc_nums.has(n):
					vanilla_items.append(vid)
				elif pbag_loc_nums.has(n):
					vanilla_pbags.append(vid)
				elif key_loc_nums.has(n):
					vanilla_keys.append(vid)
				break

# --------------------------------------------- puzzles re-roll + collection
## Rando_generate:239-260: random_set_seed(SEED) -> new_quest_init_puzzles(3)
## -> collect the sequences' spells (dl_spell_sequence_spells). The file start
## repeats exactly this with the same seed (FileSelect_Step:113-128 =
## SaveGame.file_start_puzzles), so the logic checks the sequences the tablets
## will ask for.
func reroll_puzzles() -> void:
	GmEngineRng.set_seed(seed_val)
	var roll := SaveGame.roll_puzzles(SaveGame.RANDO_SPELL_SEQUENCE_COUNT)
	seq_strings = {}
	seq_spells = []
	for i in 3:
		var s := ""
		for bit in roll.sequences[i]:
			s += hex2(int(bit))
			var nm: String = SPELL_BY_HEX.get(hex2(int(bit)), "")
			if nm != "" and not seq_spells.has(nm):
				seq_spells.append(nm)
		seq_strings["_Spell_Sequence%s" % hex2(i + 1)] = s

# -------------------------------------------------------- palettes (R4f)
## colour_get_hue / _saturation / _value. The runner works in 32-bit floats and rounds
## at the end; measured on 9000 colours of the shipped game (probe_services hsv_).
static func _hsv_of(hex: String) -> Array:
	var c := Color(hex)
	var v := Vector3(c.r8 / 255.0, c.g8 / 255.0, c.b8 / 255.0)      # stored as 32 bits
	var mx := maxf(v.x, maxf(v.y, v.z))
	var t := Vector3(mx - minf(v.x, minf(v.y, v.z)), 0, 0)
	if t.x == 0.0:
		return [0, 0, maxi(c.r8, maxi(c.g8, c.b8))]
	if mx == v.x:
		t.y = (v.y - v.z) / t.x * 60.0
	elif mx == v.y:
		t.y = ((v.z - v.x) / t.x + 2.0) * 60.0
	else:
		t.y = ((v.x - v.y) / t.x + 4.0) * 60.0
	if t.y < 0.0:
		t.y += 360.0
	t.z = t.x / mx
	return [floori(t.y / 360.0 * 255.0 + 0.5), floori(t.z * 255.0 + 0.5),
		maxi(c.r8, maxi(c.g8, c.b8))]

## make_colour_hsv, measured the same way.
static func _make_hsv(h: int, s: int, v: int) -> String:
	h = ((h % 256) + 256) % 256
	s = clampi(s, 0, 255)
	v = clampi(v, 0, 255)
	var hf := float(h) * 6.0 / 255.0
	var i := int(floorf(hf)) % 6
	var f := hf - floorf(hf)
	var p := int(roundf(v * (255.0 - s) / 255.0))
	var q := int(roundf(v * (255.0 - s * f) / 255.0))
	var t := int(roundf(v * (255.0 - s * (1.0 - f)) / 255.0))
	var rgb: Array
	match i:
		0: rgb = [v, t, p]
		1: rgb = [q, v, p]
		2: rgb = [p, v, t]
		3: rgb = [p, q, v]
		4: rgb = [t, p, v]
		_: rgb = [v, p, q]
	return "#%02X%02X%02X" % rgb

const C_BLK1 := "#010101"

static var _pal_db := {}          # data/rando_palette_pis.json (lazy)

static func palette_db() -> Dictionary:
	if _pal_db.is_empty():
		_pal_db = SceneLoader.load_json("res://data/rando_palette_pis.json")
	return _pal_db

## key-colour collision guard (get_random_palette2's switch): a roll that
## lands EXACTLY on a pal-swap KEY colour snaps to a dl_COLOR01 grid entry
## (per-slot GM index tables) or C_BLK1 for the shade.
const _SNAP_MID := {0: [13, 4], 1: [12, 1], 2: [3, 2], 3: [7, 1],
	4: [9, 2], 5: [0, 1], 6: [13, 2], 7: [5, 2]}       # W R B G Y M K C
const _SNAP_HGH := {0: [13, 9], 1: [12, 3], 2: [3, 3], 3: [7, 2],
	4: [9, 3], 5: [0, 3], 6: [13, 7], 7: [5, 3]}

static func _snap_key(hex: String, tbl) -> String:
	var cfg := Palette._config()
	var bases: Array = cfg.base_colors
	for i in bases.size():
		if Color(hex) == Color(str(bases[i])):
			if tbl == null:
				return C_BLK1                          # shade lane
			var rc: Array = tbl.get(i, [13, 2])
			var lst: Array = cfg.dl_COLOR01
			var ci: int = rc[0] * int(cfg.colorgrid_clms) + rc[1]
			return str(lst[ci]) if ci < lst.size() else C_BLK1
	return hex

## get_random_palette2.gml -> 8 "#RRGGBB" [W=hgh R=mid B=shd G=BLK x2].
func _grp2(base_hue: int) -> Array:
	var grey := base_hue == -2
	var bh := base_hue
	if bh < 0:
		bh = _irandom(255)
	bh &= 255
	var sat := 0
	if not grey:
		var smn := int(_choose([48, 48, 80, 80, 80, 80, 80,
			112, 112, 112, 112, 112, 112, 112]))
		sat = smn + _irandom(232 - smn)
	var lmn := int(_choose([27, 27, 48, 48, 48, 48, 48, 48,
		67, 67, 67, 67, 67]))
	var lum := lmn + _irandom(119 - lmn)
	var mid := _snap_key(_make_hsv(bh, sat, lum), _SNAP_MID)
	var mid_hsv := _hsv_of(mid)
	var h2 := (bh + 256 + _irandom(31) * int(_choose([1, -1]))) % 256
	var s2 := 0
	if not grey:
		var smn2 := maxi(24, int(mid_hsv[1]) - 160)
		var smx2 := mini(240, int(mid_hsv[1]) + 160)
		s2 = clampi(smn2 + _irandom(smx2 - smn2), 0, 255)
	var v2 := clampi(int(mid_hsv[2]) + 48 + _irandom(48), 0, 255)
	var hgh := _snap_key(_make_hsv(h2, s2, v2), _SNAP_HGH)
	var h3 := (bh + 256 + _irandom(31) * int(_choose([1, -1]))) % 256
	var s3 := 0
	if not grey:
		var smn3 := maxi(24, int(mid_hsv[1]) - 160)
		var smx3 := mini(240, int(mid_hsv[1]) + 160)
		s3 = smn3 + _irandom(smx3 - smn3)
	var v3 := clampi(int(floorf(int(mid_hsv[2]) * 0.33)), 0, 255)
	var shd := _snap_key(_make_hsv(h3, s3, v3), null)
	return [hgh, mid, shd, C_BLK1, hgh, mid, shd, C_BLK1]

## Rando_randomize_palettes.gml — rows generate UNCONDITIONALLY (:1-8 only
## latches the runtime pref). GM keeps one whole-palette string per ROOM; the
## port keeps what was rolled: a row per dungeon AREA (its rooms all get the
## same three pieces) and a row per non-dungeon ROOM.
const DUNGEON_AREAS := ["PalcA", "PalcB", "PalcC", "PalcD", "PalcE",
	"PalcF", "PalcG", "PalcH"]
## the 15 base-hue colours (:13-27, GM BGR ints -> hex)
const BASE_HUE_COLORS := ["#FF0000", "#FF4900", "#FF7F00", "#FFC000",
	"#FFFF00", "#AAFF00", "#00FF00", "#00FFAA", "#00FFFF", "#0080FF",
	"#0000FF", "#6600FF", "#AA00FF", "#FF00FF", "#FF007F"]

## g.dl_AREA_NAME (g_Create.gml:2194-2208) without the dungeons (:174-179).
const PALETTE_AREAS := ["_WestA_", "_DthMt_", "_EastA_", "_MazIs_", "_TownA_", "_TownB_"]


## The tile file of a room in this quest (Rando_randomize_palettes.gml:185-200).
static func room_file(spawn_db: Dictionary, room: String, quest: int) -> String:
	var tile := str(spawn_db.get("rooms", {}).get(room, {}).get("tile", ""))
	return SceneLoader.second_map(tile) if quest == 2 else tile


func randomize_palettes(spawn_db: Dictionary) -> void:
	_srand(seed_val)                                   # :10
	var hues: Array = []
	for hc in BASE_HUE_COLORS:                         # :28-40 (walked N-1..0)
		hues.append(int(_hsv_of(str(hc))[0]))
	for i in range(hues.size() - 1, -1, -1):
		hues[i] = (int(hues[i]) + 256 + _irandom(5) * int(_choose([1, -1]))) % 256
	hues.append(-2)                                    # :41 greyscale sentinel
	_shuffle(hues)
	for i in range(1, DUNGEON_AREAS.size() + 1):       # :53-112
		var p1 := _grp2(int(hues[i]))
		var p2 := _grp2(int(hues[(i + 1) % hues.size()]))
		# BGR4's "B" slot = BGR1's B-slot (= the shade) dimmed, value [4,64]
		var bh := _hsv_of(str(p1[2]))
		var b4 := _make_hsv(int(bh[0]), int(bh[1]), clampi(int(bh[2]), 4, 64))
		set_sd("_Palette_RandoArea_%s_" % DUNGEON_AREAS[i - 1],
			{"bgr1": p1, "bgr2": p2, "bgr4_b": b4})
	# non-dungeon lane (:170-307): per ROOM, re-roll 1 (1/16: 2) used BGR
	# column(s) of its tile file; rooms that share a file roll apart. GM QUIRK
	# kept: each k splices the PRISTINE palette and overwrites the row -> only
	# the LAST column survives
	var tdb: Dictionary = palette_db().get("tiles", {})
	for area in PALETTE_AREAS:
		for n in 256:
			var room := "%s%s" % [area, "00" if n == 0 else "%X" % n]
			var file := room_file(spawn_db, room, quest_num)
			var used: Array = Array(tdb.get(file, {}).get("used", [])).duplicate()
			if used.is_empty():
				continue
			_shuffle(used)
			var count := 1 + (1 if _irandom(15) == 0 else 0) # :291-292
			count = mini(count, used.size())
			for k in count:
				set_sd("_Palette_Rando" + room, {"tile": file,
					"col": int(used[k]), "pal": _grp2(-1)})
	# PC + cucco tunic tiers (:262-293)
	var named: Dictionary = palette_db().get("named_colors", {})
	var tunics: Array = [named.C_WHT2, named.C_GRY4, named.C_BLK1]
	for fam in ["BLU", "VLT", "PUR", "MGN", "PNK", "RED", "ORG", "YLW"]:
		for t in [2, 3, 4]:
			tunics.append(named["C_%s%d" % [fam, t]])
	var greens: Array = []                             # :278 green choose-trio:
	for t in [4, 3, 2]:                                # GM works out the last argument
		greens.push_front(named[str(_choose(["C_YGR%d" % t, "C_GRN%d" % t,   # first
			"C_GRB%d" % t]))])
	tunics.append_array(greens)
	for t in [2, 3, 4]:
		tunics.append(named["C_CYN%d" % t])
	var brights: Array = []                            # :280-283
	for fam in ["BLU", "VLT", "PUR", "MGN", "PNK", "RED", "ORG", "YLW",
			"YGR", "GRN", "GRB", "CYN"]:
		brights.append(named["C_%s1" % fam])
	_shuffle(brights)
	for bi in 4:
		tunics.append(brights[bi])
	_shuffle(tunics)
	# port PC channels: skin #FCBCB0 / hair #887000 (PAL_PC_1 slots 0/2 =
	# player.gd PC_PALETTE); cucco legs/body = palettes.json pc_cucco row 1
	var cuc: Array = Palette._config().get("pc_cucco", {}).get("cucco1", [])
	var legs := str(cuc[0]) if cuc.size() > 0 else "#FCBCB0"
	var body := str(cuc[1]) if cuc.size() > 1 else "#FCFCFC"
	set_sd("_Palette_PC01", {"tiers": [
		["#FCBCB0", tunics[0], "#887000"],
		["#FCBCB0", tunics[1], "#887000"],
		["#FCBCB0", tunics[2], "#887000"]]})
	set_sd("_Palette_Cucco01", {"tiers": [
		[legs, body, tunics[3]],
		[legs, body, tunics[4]],
		[legs, body, tunics[5]]]})


# ------------------------------------------------------------ prepare_hints
## Rando_prepare_hints.gml (the VER-2 model): choose each location's hint
## dialogue, shuffle the hint-NPC census order, build the hint-item list.
## Runs whenever item rando is on regardless of the hint SETTINGS (GM ditto,
## Rando_generate:975-978) — the runtime gates control visibility.
func prepare_hints() -> void:
	_srand(seed_val)                                   # :1
	for i in range(1, loc_nums.size() + 1):            # :5 Location_COUNT
		var opts: Array = []
		var j := 1
		while true:                                    # :8-17
			var d = locations.get(hex2(i) + "_Hint" + hex2(j))
			if d == null:
				break
			opts.append(str(d))
			j += 1
		if opts.size():
			_shuffle(opts)
			var dlg := str(opts[0])
			# boss-name avoidance only under boss rando (:22-34; R5-gated)
			if dungeon_boss_on and opts.size() > 1:
				for b in range(BOSS_NAMES.size() - 1, -1, -1):
					if dlg.find(str(BOSS_NAMES[b])) != -1:
						dlg = str(opts[1])
						break
			locations[hex2(i) + "_ChosenHintDialogue"] = dlg
	hint_loc_nums_shuffled = []                        # :42-49
	for k in range(int(hint_db().get("hint_count", 0)), 0, -1):
		hint_loc_nums_shuffled.append(k)
	_shuffle(hint_loc_nums_shuffled)
	hint_items = ["_CANDLE", "_GLOVE", "_RAFT", "_BOOTS", "_FLUTE", "_CROSS",
		"_HAMMER", "_BRACELET", "_BOOK", "_RFAIRY", "_NOTE", "_ALLKEY",
		"_TROPHY", "_MIRROR", "_FLOWER", "_CHILD", "_MASK",
		"_MEAT", "_SHIELD", "_RING", "_PENDANT", "_SWORD"]   # :50-53


## Rando_is_qual_hint_location.gml — the 38-case reachability switch keyed
## `<GM rm name><scene hint num>` (both 2-hex; GM hex_str pads to EVEN
## length, so GM room names are the padded "_TownA_01" form — the census
## bakes it as rm_gm).
func _town_qual(town: String) -> int:
	# val(dm_save_data[_Town_Rando<t>A], <t>) then Rando_is_qual_location
	return RandoQual.is_qual_location(self,
		str(sd("_Town_Rando" + town + "A", town)))

func is_qual_hint_location(scene_name: String, scene_hint_num: int) -> int:
	match scene_name + hex2(scene_hint_num):
		"_TownA_0101", "_TownA_0102", "_TownA_0103", "_TownA_0201", \
		"_TownA_0202", "_TownA_4101", "_TownA_5001":
			return _town_qual("_Rauru")
		"_TownA_0401", "_TownA_0402", "_TownA_0501", "_TownA_4201":
			return _town_qual("_Ruto")
		"_TownA_0701", "_TownA_0801":
			return _town_qual("_Saria")
		"_TownA_0901", "_TownA_0A01", "_TownA_0B01":
			return _town_qual("_Mido")
		"_TownA_0C01", "_TownA_0C02", "_TownA_0D01", "_TownA_0E01":
			return _town_qual("_Nabooru")
		"_TownA_0F01", "_TownA_1001", "_TownA_1101", "_TownA_7C01":
			return _town_qual("_Darunia")
		"_TownA_1201", "_TownA_1202", "_TownA_1301", "_TownA_1302", \
		"_TownA_4C01", "_TownA_5801", "_TownA_7101":
			return _town_qual("_New_Kasuto")
		"_TownA_4E01", "_TownA_4F01":
			if _town_qual("_Old_Kasuto") and is_attainable(["_CROSS"]):
				return 1
		"_TownA_4A01":
			# only under town rando AND the row must EXIST (no default)
			if town_locations_on:
				var t = sd_map.get("_Town_Rando_DaruniaA")
				if t != null and RandoQual.is_qual_location(self, str(t)) \
						and str(t) in ["_Ruto", "_Nabooru", "_New_Kasuto"]:
					return 1
		"_WestA_2401", "_WestA_3801":
			return RandoQual.can_reach_RoyalCemetery(self)
		"_WestA_3701":
			return RandoQual.can_reach_Saria2(self)
		"_EastA_6B01":
			if RandoQual.can_reach_DaruniaField(self) \
					and is_attainable(["_BOOTS"]):
				return 1
	return 0


# ----------------------------------------------------------- generate_hints
## Rando_generate_hints.gml — VER 2: the VER-1 NPC block (:4-161) is DEAD
## (g_Create:104); what remains is a re-seed + THE ZELDA HINT (:162-289).
func _pick_loc_hint(loc_num_: int, item_id: String):
	var opts: Array = []
	for j in range(1, 33):                             # :171 j <= 32
		var d = locations.get(hex2(loc_num_) + "_Hint" + hex2(j))
		if d == null:
			break
		opts.append(str(d))
	if opts.is_empty():
		return null
	_shuffle(opts)
	var dlg := str(opts[0])
	var pos := dlg.find("&")
	if pos != -1:                                      # :184-190
		dlg = dlg.substr(0, pos) + gml_string_letters(item_id).to_upper() \
			+ dlg.substr(pos + 1)
	return dlg

func generate_hints() -> void:
	_srand(seed_val)                                   # :162
	var dlg = null
	var item_id := ""
	match zelda_hint:
		1:                                             # :166-193 FLUTE
			item_id = "_FLUTE"
			if flute_loc_num:
				dlg = _pick_loc_hint(flute_loc_num, item_id)
		2:                                             # :194-221 ALLKEY
			item_id = "_ALLKEY"
			if allkey_loc_num:
				dlg = _pick_loc_hint(allkey_loc_num, item_id)
		3:                                             # :222-276 JUMP TOWN
			item_id = "_JUMP"
			var town := str(sd("_JUMP_Location", ""))
			# town rando default = the town itself (:224; R5-gated rows)
			var ow_town := str(sd("_Town_Rando" + town + "A", town))
			var opts: Array = []
			match town:                                # NO _Nabooru case —
				"_Rauru":                              # GM quirk kept
					opts.append("THE JUMP<SPELL IS<IN RAURU.")
					if ow_town in ["_Rauru", "_Ruto"]:
						opts.append("JUMP SPELL<IS IN A<NEARBY<TOWN.")
					opts.append("JUMP SPELL<IS IN A<FOREST<TOWN.")
				"_Ruto":
					opts.append("THE JUMP<SPELL IS<IN RUTO.")
					opts.append("YOU NEED<THE TROPHY<FOR THE<JUMP SPELL")
					if ow_town in ["_Rauru", "_Ruto"]:
						opts.append("JUMP SPELL<IS IN A<NEARBY<TOWN.")
				"_Saria":
					opts.append("THE JUMP<SPELL IS<IN SARIA.")
					opts.append("YOU NEED<THE MIRROR<FOR THE<JUMP SPELL")
					opts.append("JUMP SPELL<IS IN A<CURSED<TOWN.")
				"_Mido":
					opts.append("THE JUMP<SPELL IS<IN MIDO.")
					opts.append("YOU NEED<THE FLOWER<FOR THE<JUMP SPELL")
				"_Darunia":
					opts.append("THE JUMP<SPELL IS<IN DARUNIA")
					opts.append("YOU NEED<THE CHILD<FOR THE<JUMP SPELL")
					opts.append("JUMP SPELL<IS IN A<CURSED<TOWN.")
				"_New_Kasuto":
					opts.append("THE JUMP<SPELL IS<IN<NEW KASUTO")
					opts.append("YOU NEED<THE HAMMER<FOR THE<JUMP SPELL")
					opts.append("JUMP SPELL<IS IN A<KASUTO<TOWN.")
					opts.append("JUMP SPELL<IS IN A<FOREST<TOWN.")
				"_Old_Kasuto":
					opts.append("THE JUMP<SPELL IS<IN<OLD KASUTO")
					opts.append("YOU NEED<THE CROSS<FOR THE<JUMP SPELL")
					opts.append("JUMP SPELL<IS IN A<KASUTO<TOWN.")
			if opts.size():
				_shuffle(opts)
				dlg = opts[0]
	if dlg != null:                                    # :278-289
		var cnt := int(gml_val(sd("_Rando_Hint_Count", 0), 0)) + 1
		set_sd("_Rando_Hint_Count", cnt)
		set_sd("_Rando_Hint" + hex2(cnt) + "_Dialogue_Datakey", "_Zelda_Hint")
		set_sd("_Rando_Hint" + hex2(cnt) + "_Dialogue", str(dlg))
		set_sd("_Rando_Hint" + hex2(cnt) + "_Item", item_id)
		set_sd("_Rando_Hint_Zelda_Hint_Hint_Num", cnt)
		set_sd("_Rando_Hint_Zelda_Hint", str(dlg))
		set_sd("_Zelda_Hint_Dialogue", str(dlg))


# ------------------------------------------------------------- set_data_1a
## Rando_set_data_1a.gml (hint attach = :142-213, live since R6b).
func set_data_1a(loc_num: int, item_id: String) -> int:
	var itype := item_id
	for pfx in ["_HEART", "_MAGIC", "_1UP", "_PBAG", "_KEY"]:
		if item_id.begins_with(pfx):
			itype = pfx
			break
	var already := false
	if spells_list.has(item_id):                       # Rando_is_spell
		if spells_placed.has(item_id): already = true
		else: spells_placed.append(item_id)
	elif itype == "_KEY" or item_id.begins_with("_KEY"):
		if keys_placed.has(item_id): already = true
		else: keys_placed.append(item_id)
	else:
		if items_placed.has(item_id): already = true
		else:
			items_placed.append(item_id)
			if item_id == "_FLUTE":
				flute_loc_num = loc_num                 # :63-64
	if already:
		sdm("*** %s HAS ALREADY BEEN PLACED!! ***" % item_id)
		return 0
	var dk1 := "_Location" + hex2(loc_num)
	var sdk := str(gml_val(locations.get(hex2(loc_num) + "_Spawn_Datakey"), "undefined"))
	set_sd(dk1 + "_Spawn_Datakey", sdk)
	set_sd(dk1 + "_Item_ID_Randomized", item_id)
	set_sd(sdk + "_Item_ID_Randomized", item_id)
	set_sd(item_id + "_Location_Num_Randomized", loc_num)
	if spells_list.has(item_id):                        # :101-118
		var rm := str(locations.get(hex2(loc_num) + "_Rm_Name", ""))
		for tn in towns_list:
			if int(gml_val(locations.get(str(tn) + "_Spell_Location_Num"), -1)) == loc_num:
				set_sd(dk1 + "_Spell", sd(str(tn) + "_Spell", "undefined"))
				set_sd(item_id + "_Location", tn)
				set_sd(item_id + "_Town_Name", tn)
				set_sd(dk1 + "_Town_Name", tn)
		sdm("SPELL  %s  PLACED!" % item_id)
		return 1
	placement_num += 1
	placements_log.append([loc_num, item_id])
	sdm("$%s. loc $%s: #(%s)#  %s - %s" % [hex2(placement_num),
		hex2(loc_num), item_id,
		str(locations.get(hex2(loc_num) + "_Rm_Name", "?")),
		str(locations.get(hex2(loc_num) + "_Description", "location?"))])
	# R6b hint attach (:142-213, VER 2): pin this item's hint to the first
	# QUALIFYING hint NPC in the shuffled census order. Skips: _ALLKEY under
	# key rando (:144), _MASK outside q2 (:146), the Zelda-hint item (:148).
	if hint_items.has(item_id) \
			and not (key_locations_on and item_id == "_ALLKEY") \
			and (quest_num == 2 or item_id != "_MASK") \
			and (zelda_hint == 0 or zelda_hint == 3
				or (zelda_hint == 1 and item_id != "_FLUTE")
				or (zelda_hint == 2 and item_id != "_ALLKEY")):
		var hdb_hints: Array = hint_db().get("hints", [])
		var hint_was_set := false
		var hint_dlg = locations.get(hex2(loc_num) + "_ChosenHintDialogue")
		if hint_loc_nums_shuffled.size() and hint_dlg != null:  # :150,:161
			for i in hint_loc_nums_shuffled.size():
				var hrow: Dictionary = hdb_hints[int(hint_loc_nums_shuffled[i]) - 1]
				# GM churns items_placed (delete :163-167, re-add :193-196)
				items_placed.erase(item_id)
				if is_qual_hint_location(str(hrow.rm_gm), int(hrow.scene_num)):
					var dlg := str(hint_dlg)
					var pos := dlg.find("&")
					if pos != -1:                       # :170-176
						dlg = dlg.substr(0, pos) \
							+ gml_string_letters(item_id).to_upper() \
							+ dlg.substr(pos + 1)
					var cnt := int(gml_val(sd("_Rando_Hint_Count", 0), 0)) + 1
					var ddk := str(hrow.dk)
					set_sd("_Rando_Hint_Count", cnt)
					set_sd("_Rando_Hint" + hex2(cnt) + "_Dialogue_Datakey", ddk)
					set_sd("_Rando_Hint" + hex2(cnt) + "_Dialogue", dlg)
					set_sd("_Rando_Hint" + hex2(cnt) + "_Item", item_id)
					set_sd("_Rando_Hint" + ddk + "_Hint_Num", cnt)
					set_sd("_Rando_Hint" + ddk, dlg)
					hint_was_set = true
					hint_loc_nums_shuffled.remove_at(i)
					sdm("%s hint dialogue '%s' set to datakey %s. Hint location id: %s%s"
						% [item_id, dlg, ddk, str(hrow.rm_gm),
						hex2(int(hrow.scene_num))])
				if not items_placed.has(item_id):
					items_placed.append(item_id)
				if hint_was_set:
					break
			if not hint_was_set:
				sdm("!!! WARNING !!!  [%s]  DID NOT GET A HINT !!!" % item_id)
	# CONTROL_ALLKEY=2 lazy placement (:226-238)
	if allkey_loc_num != 0 and not key_locations_on \
			and item_id != "_ALLKEY" and not items_placed.has("_ALLKEY"):
		var lid := str(gml_val(locations.get(hex2(allkey_loc_num) + "_Location_ID"), "undefined"))
		if RandoQual.is_qual_location(self, lid) and set_data_1a(allkey_loc_num, "_ALLKEY"):
			locations_remaining.erase(allkey_loc_num)
	# keys-randomized vanilla-ALLKEY-spot backfill (:239-247)
	if key_locations_on and item_id != "_ALLKEY" and not items_placed.has("_ALLKEY"):
		var an := int(gml_val(locations.get("_ALLKEY_Location_Num"), 0))
		if an != 0:
			var lid2 := str(gml_val(locations.get(hex2(an) + "_Location_ID"), "undefined"))
			if RandoQual.is_qual_location(self, lid2):
				set_data_1a(an, "_ALLKEY")
	# FallingKey backfill (:248-286)
	if key_locations_on and falling_key_placed == 0 \
			and falling_key_loc_num != loc_num and falling_key_item != item_id:
		var fid = null
		if include_pbag and _irandom(1):
			for c in range(pool_c.size() - 1, -1, -1):
				if vanilla_pbags.has(pool_c[c]):
					fid = pool_c[c]
					break
		if fid == null and remaining_keys.size():
			fid = remaining_keys[0]
		if fid != null and RandoQual.is_qual_location(self, falling_key_loc_id, str(fid)) \
				and set_data_1a(falling_key_loc_num, str(fid)):
			falling_key_placed = 1
			pool_c.erase(fid)
			remaining_keys.erase(fid)
	if pool_a.has(item_id):                             # :287-290
		qualified_locations_old = qualified_locations.duplicate()
	return 1

# --------------------------------------------------- set_loc_num_options
## Rando_set_loc_num_options.gml (METHOD 2 default = one candidate per
## category + obscure ticketing; METHOD 1 = every qualified spot).
func set_loc_num_options(item_id: String, method := 2) -> void:
	method = clampi(method, 1, 2)
	var newloc_boost := pool_a.has(item_id)
	qualified_locations = []
	var loc_cats: Array = []
	loc_num_options = []
	for i in range(locations_remaining.size() - 1, -1, -1):
		var n := int(locations_remaining[i])
		var lid := str(gml_val(locations.get(hex2(n) + "_Location_ID"), ""))
		if RandoQual.is_qual_location(self, lid, item_id):
			qualified_locations.append(n)
			if method == 1:
				loc_num_options.append(n)
			else:
				var cat = locations.get(hex2(n) + "_Category")
				var ob := int(gml_val(locations.get(hex2(n) + "_Obscure"), -1))
				if ob != 2 and ob != 3:
					if cat != null and not loc_cats.has(cat):
						loc_cats.append(cat)
						loc_num_options.append(n)
	if method == 2:
		for i in range(qualified_locations.size() - 1, -1, -1):
			var n := int(qualified_locations[i])
			var cat = locations.get(hex2(n) + "_Category")
			var ob := int(gml_val(locations.get(hex2(n) + "_Obscure"), -1))
			if ob == 2 or ob == 3:
				var okey := "_Obscure" + hex2(ob)
				if cat != null and not loc_cats.has(cat) \
						and not loc_cats.has(okey) \
						and not loc_num_options.has(n):
					loc_cats.append(okey)
					loc_num_options.append(n)
	qualified_locations_new = []
	if qualified_locations.size() > qualified_locations_old.size():
		for n in qualified_locations:
			if not qualified_locations_old.has(n):
				qualified_locations_new.append(n)
	if loc_num_options.size():
		var opts := loc_num_options.duplicate()
		loc_num_options = []
		for i in range(opts.size() - 1, -1, -1):
			var n := int(opts[i])
			var ob := int(gml_val(locations.get(hex2(n) + "_Obscure"), -1))
			var count := 1
			if limit_obscure:
				match ob:
					2: count = 3
					3: count = 1
					_: count = 10 + int(newloc_boost and qualified_locations_new.has(n))
			elif newloc_boost:
				count = 10 + int(qualified_locations_new.has(n))
			for r in count:
				loc_num_options.append(n)

# --------------------------------------------------------------- sweeps
## Rando_sweep_spells/skills/keys/combo.gml
func sweep_spells() -> void:
	for i in spells_list.size():
		if spells_placed.size() >= spells_list.size():
			break
		var sp := str(spells_list[i])
		if not spells_placed.has(sp):
			var n := int(gml_val(sd_map.get(sp + "_Location_Num"), 0))
			var rm := str(gml_val(locations.get(hex2(n) + "_Rm_Name"), "undefined"))
			if RandoQual.is_qual_location(self, rm + "_Spell"):
				set_data_1a(n, sp)

func sweep_skills() -> void:
	for i in skills_list.size():
		if skills_placed.size() >= skills_list.size():
			break
		var sk := str(skills_list[i])
		if not skills_placed.has(sk) and RandoQual.is_qual_location(self, sk):
			skills_placed.append(sk)
			sdm("SKILL  '%s'  PLACED!" % sk)

func sweep_keys(will_add: int) -> void:
	for i in vanilla_keys.size():
		if keys_placed.size() >= vanilla_keys.size():
			break
		var kid := str(vanilla_keys[i])
		if not keys_placed.has(kid):
			var n := int(gml_val(locations.get(kid + "_Location_Num"), 0))
			var lid := str(gml_val(locations.get(hex2(n) + "_Location_ID"), "undefined"))
			if RandoQual.is_qual_location(self, lid, kid):
				if will_add:
					set_data_1a(n, kid)
				else:
					keys_placed.append(kid)

func sweep_combo(count: int) -> void:
	for i in count:
		sweep_spells()
		sweep_skills()
		place_keys(int(i == 0), 1)

# ------------------------------------------------------------ place_keys
## Rando_place_keys.gml (both branches)
func place_keys(placement_count: int, will_add: int) -> void:
	if key_locations_on:
		if placement_count == 0:
			return
		var i := 0
		while i < placement_count:
			var rolled := false
			for j in range(remaining_keys.size() - 1, -1, -1):
				var kid := str(remaining_keys[j])
				set_loc_num_options(kid)
				if loc_num_options.size():
					rolled = true
					_shuffle(loc_num_options)
					var n := int(loc_num_options[0])
					if set_data_1a(n, kid):
						remaining_keys.erase(kid)
						locations_remaining.erase(n)
						if remaining_keys.is_empty() or locations_remaining.is_empty():
							i = placement_count
						break
			i += 1
			if not rolled:                             # further rounds would change nothing
				break
	else:
		for i in vanilla_keys.size():
			if keys_placed.size() >= vanilla_keys.size():
				break
			var kid := str(vanilla_keys[i])
			if not keys_placed.has(kid) and remaining_keys.has(kid):
				var n := int(gml_val(locations.get(kid + "_Location_Num"), 0))
				var lid := str(gml_val(locations.get(hex2(n) + "_Location_ID"), "undefined"))
				if RandoQual.is_qual_location(self, lid, kid):
					if will_add:
						if set_data_1a(n, kid):
							remaining_keys.erase(kid)
							if kid == falling_key_item:
								falling_key_placed = 1
					else:
						keys_placed.append(kid)

# ------------------------------------------- container pieces (METHOD 2 aid)
## Rando_place_container_pieces.gml
func place_container_pieces(heart_count: int, magic_count: int) -> void:
	for i in 2:
		var t := "_MAGIC" if i else "_HEART"
		var cnt := magic_count if i else heart_count
		for j in cnt:
			if locations_remaining.is_empty() or pool_c.is_empty():
				return
			for k in range(pool_c.size() - 1, -1, -1):
				var iid := str(pool_c[k])
				if iid.begins_with(t):
					set_loc_num_options(iid, 1)
					if loc_num_options.size():
						_shuffle(loc_num_options)
						var n := int(loc_num_options[0])
						if set_data_1a(n, iid):
							pool_c.erase(iid)
							locations_remaining.erase(n)
							break

# --------------------------------------------------- items_1a_1 + items_1a
## Rando_randomize_items_1a_1.gml
func items_1a_1(item_id: String) -> void:
	if is_attainable([item_id]):
		return
	set_loc_num_options(item_id, 1)
	if loc_num_options.size():
		_shuffle(loc_num_options)
		var n := int(loc_num_options[0])
		if set_data_1a(n, item_id):
			prog1.erase(item_id)
			locations_remaining.erase(n)
			sweep_combo(2)

const QUEST_ITEM_BY_TOWN := {"_Ruto": "_TROPHY", "_Saria": "_MIRROR",
	"_Mido": "_FLOWER", "_Darunia": "_CHILD", "_Old_Kasuto": "_CROSS"}

## Rando_randomize_items_1a.gml — the Mido-harbor bootstrap
func items_1a() -> void:
	var qualified_towns := ["_Ruto", "_Saria", "_Mido", "_Darunia", "_Old_Kasuto"]
	var t1 := str(sd("_Town_Rando_RauruB", "_Rauru"))
	var s1 := str(sd(t1 + "_Spell", "_PROTECT"))
	var t2 := str(sd("_Town_Rando_RutoB", "_Ruto"))
	var s2 := str(sd(t2 + "_Spell", "_JUMP"))
	var t3 := str(sd("_Town_Rando_SariaB", "_Saria"))
	var s3 := str(sd(t3 + "_Spell", "_HEAL"))
	var mido_q := RandoQual.is_qual_location(self, "_Mido")
	var saria_q := RandoQual.is_qual_location(self, "_Saria")
	if not mido_q and not saria_q \
			and not (s1 in ["_JUMP", "_FAIRY", "_FIRE"]) \
			and not (s2 in ["_JUMP", "_FAIRY", "_FIRE"]) \
			and not (s3 in ["_JUMP", "_FAIRY", "_FIRE"]):
		var l1: Array = []
		if not is_attainable(["_RAFT"]):
			l1.append("_RAFT")
		if not is_attainable(["_HAMMER"]):
			l1.append("_HAMMER")
		if l1.size() and _irandom(63) == 0:
			for i in range(l1.size() - 1, -1, -1):
				items_1a_1(str(l1[i]))
	mido_q = RandoQual.is_qual_location(self, "_Mido")
	saria_q = RandoQual.is_qual_location(self, "_Saria")
	if not mido_q and not saria_q:
		var options: Array = ["_GLOVE", "_BRACELET"]
		match rauru_pass_ver:                 # :41-58 (ver 3 live)
			1: options.append("_HAMMER")
			2: options.append("_FLUTE")
		for i in [1, 0]:
			var tn: String = [t1, t2][i]
			var ts: String = [s1, s2][i]
			if ts in ["_JUMP", "_FIRE"] and qualified_towns.has(tn):
				if ts != "_JUMP" or darkroom_difficulty >= 1:
					if QUEST_ITEM_BY_TOWN.has(tn):
						options.append(QUEST_ITEM_BY_TOWN[tn])
		if options.size():
			_shuffle(options)
			items_1a_1(str(options[0]))
	mido_q = RandoQual.is_qual_location(self, "_Mido")
	saria_q = RandoQual.is_qual_location(self, "_Saria")
	if not mido_q and saria_q:                 # :101-224
		var options2: Array = ["_HAMMER"]
		var l1: Array = []
		if t3 == "_Old_Kasuto" and s3 == "_FIRE":
			options2.append("_CROSS")
		else:
			if s3 == "_FIRE" and QUEST_ITEM_BY_TOWN.has(t3):
				options2.append(QUEST_ITEM_BY_TOWN[t3])
			options2.append("_NOTE")
			if not are_attainable(["_JUMP", "_FAIRY"]):
				for i in [2, 1, 0]:
					var tn: String = [t1, t2, t3][i]
					var ts: String = [s1, s2, s3][i]
					if ts in ["_JUMP", "_FAIRY"] and QUEST_ITEM_BY_TOWN.has(tn):
						var qi: String = QUEST_ITEM_BY_TOWN[tn]
						if not is_attainable([qi]):
							l1.append(qi)
			if l1.size() == 2 or are_attainable(["_JUMP", "_FAIRY"]):
				options2.append("_JUMP_FAIRY")
		if options2.size():
			_shuffle(options2)
			var iid := str(options2[0])
			if iid in ["_NOTE", "_JUMP_FAIRY"]:
				if darkroom_difficulty < 2 and not is_attainable(["_CANDLE", "_FIRE"]):
					iid = "_CANDLE"                    # GM reuses _item_id, so the jump/fairy
					items_1a_1(iid)                    # pick falls to the note after a candle
				if iid == "_JUMP_FAIRY":
					for i in range(l1.size() - 1, -1, -1):
						items_1a_1(str(l1[i]))
				else:
					items_1a_1("_NOTE")
				if t3 == "_Old_Kasuto" and not is_attainable(["_CROSS"]):
					items_1a_1("_CROSS")
			else:
				items_1a_1(iid)
	if RandoQual.is_qual_location(self, "_Mido"):
		if not is_attainable(["_RAFT"]):
			items_1a_1("_RAFT")
	else:
		sdm("!!!! WARNING! Rando phase 1 failed to make a path to Mido Harbor. !!!!")

# ----------------------------------------------------------- items_1 core
## Rando_randomize_items_1.gml — the progression placement engine
func items_1() -> void:
	# ALLKEY pre-lottery (:8-63, CONTROL_ALLKEY == 2)
	if not key_locations_on:
		loc_num_options = []
		for i in range(locations_remaining.size() - 1, -1, -1):
			var n := int(locations_remaining[i])
			var rating := int(gml_val(locations.get(hex2(n) + "_ALLKEY_Rating"), 0))
			var ob := int(gml_val(locations.get(hex2(n) + "_Obscure"), -1))
			var count := 0
			if rating and ob != -1:
				match ob:
					2: count = 3
					3: count = 1
					_: count = [0, 4, 12, 14, 16, 18][clampi(rating, 0, 5)]
				for r in count:
					loc_num_options.append(n)
		if loc_num_options.size():
			_shuffle(loc_num_options)
			allkey_loc_num = int(loc_num_options[0])
			sdm("ALLKEY location chosen: $%s, rm: %s - %s" % [hex2(allkey_loc_num),
				str(locations.get(hex2(allkey_loc_num) + "_Rm_Name", "?")),
				str(locations.get(hex2(allkey_loc_num) + "_Description", "?"))])
	sweep_combo(2)
	if not RandoQual.is_qual_location(self, "_Mido"):
		sdm("++++ STEP: fewest items adding most progression ++++")
		items_1a()
	# STEP: place progression items (:119-205)
	sdm("++++ STEP: place progression items ++++")
	var something_placed := 0
	var max_count := prog1.size() << 4
	for i in max_count:
		if i and something_placed == 0:
			break
		something_placed = 0
		if prog1.is_empty() or locations_remaining.is_empty():
			break
		var prog2 := prog1.duplicate()
		for j in range(prog2.size() - 1, -1, -1):
			var iid := str(prog2[j])
			if items_placed.has(iid):
				continue
			set_loc_num_options(iid)
			var adds := 0
			if qualified_locations.size():
				var tn := str(gml_val(spell_quest_town.get(iid + "_Town_Name"), "0"))
				var tsp := str(gml_val(sd_map.get(tn + "_Spell"), "0"))
				# no default in GM: without town rando the row is missing and this never holds
				if prog_spells.has(tsp) \
						and RandoQual.is_qual_location(self, str(sd("_Town_Rando" + tn + "A", ""))):
					adds = 1
				else:
					var save_items := items_placed.duplicate()
					items_placed.append(iid)
					var save_keys := keys_placed.duplicate()
					place_keys(0, 0)
					for k in range(locations_remaining.size() - 1, -1, -1):
						var n2 := int(locations_remaining[k])
						var lid := str(gml_val(locations.get(hex2(n2) + "_Location_ID"), ""))
						if not qualified_locations.has(n2) \
								and RandoQual.is_qual_location(self, lid):
							adds = 1
							break
					items_placed = save_items
					keys_placed = save_keys
			if adds and loc_num_options.size():
				_shuffle(loc_num_options)
				var n3 := int(loc_num_options[0])
				if set_data_1a(n3, iid):
					something_placed = 1
					locnum_gave_prog.append(n3)
					prog1.erase(iid)
					locations_remaining.erase(n3)
					sweep_combo(2)
	sdm("All items that could've given progression have been placed.")
	# STEP: keys are progression -> place all remaining keys (:243-244)
	place_keys(remaining_keys.size(), 1)
	# STEP: leftover progression-pool items (:313-363)
	var list1 := prog1.duplicate()
	for i in range(list1.size() - 1, -1, -1):
		var iid := str(list1[i])
		if not items_placed.has(iid):
			set_loc_num_options(iid)
			if loc_num_options.size():
				_shuffle(loc_num_options)
				var n := int(loc_num_options[0])
				if set_data_1a(n, iid):
					prog1.erase(iid)
					locations_remaining.erase(n)
					sweep_spells()
					sweep_skills()
	sweep_spells()
	sweep_skills()
	place_keys(remaining_keys.size(), 1)
	# unplaced prog -> pool C (:382-395)
	if prog1.size():
		for i in range(prog1.size() - 1, -1, -1):
			var iid := str(prog1[i])
			if not items_placed.has(iid) and not pool_c.has(iid):
				pool_c.append(iid)
		_shuffle(pool_c)
	# STEP: place ALL remaining items (:425-534)
	sdm("++++ STEP: place ALL remaining items ++++")
	var rem := pool_c.duplicate()
	for i in range(rem.size() - 1, -1, -1):        # HEART/MAGIC weighted
		if locations_remaining.is_empty():
			break
		var iid := str(rem[i])
		if iid.begins_with("_HEART") or iid.begins_with("_MAGIC"):
			loc_num_options = []
			for j in range(locations_remaining.size() - 1, -1, -1):
				var n := int(locations_remaining[j])
				var lid := str(gml_val(locations.get(hex2(n) + "_Location_ID"), ""))
				if RandoQual.is_qual_location(self, lid, iid):
					var ob := int(gml_val(locations.get(hex2(n) + "_Obscure"), -1))
					for r in (3 if ob == 0 else 1):
						loc_num_options.append(n)
			if loc_num_options.size():
				_shuffle(loc_num_options)
				var n4 := int(loc_num_options[0])
				if set_data_1a(n4, iid):
					locations_remaining.erase(n4)
					pool_c.erase(iid)
	rem = pool_c.duplicate()
	for i in range(rem.size() - 1, -1, -1):        # bulk fill (:500-534)
		if locations_remaining.is_empty():
			break
		var n := int(locations_remaining[0])
		var iid := str(rem[i])
		if set_data_1a(n, iid):
			locations_remaining.erase(n)
			pool_c.erase(iid)
	sweep_spells()
	sweep_skills()
	place_keys(remaining_keys.size(), 1)
	for iid in pool_c:                              # DEBUG leftovers (:588+)
		sdm("item %s  did NOT get placed!" % iid)
	for n in locations_remaining:
		sdm("loc_num $%s did NOT get used! - %s" % [hex2(int(n)),
			str(locations.get(hex2(int(n)) + "_Description", "location?"))])
	for kid in remaining_keys:
		sdm("key %s  did NOT get placed!" % kid)

# ----------------------------------------------------- randomize_items shell
## Rando_randomize_items.gml
func randomize_items(spawn_db: Dictionary) -> void:
	_srand(seed_val)
	placement_num = 0
	allkey_loc_num = 0
	flute_loc_num = 0
	prog_spells = ["_JUMP", "_FAIRY", "_FIRE", "_REFLECT", "_ENIGMA", "_THUNDER"]
	if quest_num == 2:
		prog_spells.append("_SUMMON")
	for sp in seq_spells:
		if not prog_spells.has(sp):
			prog_spells.append(sp)
	remaining_keys = vanilla_keys.duplicate()
	if key_locations_on:
		_shuffle(remaining_keys)
	# Pool A (:52-96)
	pool_a = ["_CANDLE", "_GLOVE", "_RAFT", "_BOOTS", "_FLUTE", "_CROSS",
		"_HAMMER", "_BRACELET", "_BOOK", "_RFAIRY", "_NOTE"]
	# CONTROL_ALLKEY == 2: ALLKEY never enters pool A (:64-78 cases 0/1 only)
	for pair in [["_TROPHY", "_Ruto"], ["_MIRROR", "_Saria"],
			["_FLOWER", "_Mido"], ["_CHILD", "_Darunia"]]:
		spell_quest_town[str(pair[0]) + "_Town_Name"] = pair[1]
		pool_a.append(pair[0])
	if quest_num == 2:
		spell_quest_town["_MASK_Town_Name"] = "_Bulblin"
		pool_a.append("_MASK")
	# Pool B/C (:97-145)
	var pool_b: Array = ["_MEAT", "_SHIELD", "_RING", "_PENDANT", "_SWORD",
		"_MAP1", "_MAP2"]
	var ups := 4 if quest_num == 1 else 3
	for a in range(1, ups + 1):
		pool_b.append("_1UP" + hex2(a))
	for i in range(CONT_MIN + 1, CONT_MAX + 1):
		for j in range(1, PIECES_PER + 1):
			pool_b.append("_HEART" + hex2(i) + hex2(j))
	for i in range(CONT_MIN + 1, CONT_MAX + 1):
		for j in range(1, PIECES_PER + 1):
			pool_b.append("_MAGIC" + hex2(i) + hex2(j))
	if include_pbag:
		pool_b.append_array(vanilla_pbags)
	pool_c = pool_b.duplicate()
	_shuffle(pool_c)
	prog1 = pool_a.duplicate()
	_shuffle(prog1)
	# location pool (:161-202)
	locations_remaining = []
	for i in range(item_loc_nums.size() - 1, -1, -1):
		var n := int(item_loc_nums[i])
		if not (key_locations_on and n == int(gml_val(locations.get("_ALLKEY_Location_Num"), -2))):
			locations_remaining.append(n)
	if include_pbag:
		for i in range(pbag_loc_nums.size() - 1, -1, -1):
			locations_remaining.append(int(pbag_loc_nums[i]))
	if key_locations_on:
		for i in range(key_loc_nums.size() - 1, -1, -1):
			var n := int(key_loc_nums[i])
			if n != falling_key_loc_num:
				locations_remaining.append(n)
	_shuffle(locations_remaining)
	sdm("--- ITEM LOCATION RANDO ---")
	sdm("Remaining Locations COUNT $%s, Items $%s, Keys $%s" %
		[hex2(locations_remaining.size()),
		hex2(prog1.size() + pool_c.size()), hex2(remaining_keys.size())])
	if locations_remaining.is_empty():
		return
	items_1()
	set_sd("_WestA_40_FileName_Quest" + hex2(quest_num), "WestA_002")   # :234
	# MAP1/MAP2 shop pricing (:235-363): the price band depends on what the
	# shop spot now sells. PBAG band = the average of the vanilla pbags' XP
	# values (:296-330: per pbag, VER -> go_prop `ItmE0<ver>_XP` idx ->
	# dl_XP[idx], honoring this seed's own `_XP` rows when XP rando ran),
	# max(150, avg) ± 100; falls to the GM-authored 350/550 arm only when
	# no pbag resolves (:337-341).
	_srand(seed_val)
	var pbag_min := 0
	var pbag_max := 0
	for i in range(1, int(sd("_Total_Location_Count", 0)) + 1):
		var t := str(gml_val(locations.get(hex2(i) + "_Item_Type"), ""))
		if t == "_MAP1" or t == "_MAP2":
			var iid = sd_map.get("_Location" + hex2(i) + "_Item_ID_Randomized")
			if iid == null:
				continue
			var typ := 1
			if str(iid).begins_with("_PBAG"): typ = 2
			elif str(iid).begins_with("_HEART") or str(iid).begins_with("_MAGIC") \
					or str(iid).begins_with("_1UP"): typ = 3
			var lo := 300
			var hi := 2000
			# a town shuffle that opens with Nabooru or New Kasuto sells a needed
			# item for less (:262-274)
			if typ == 1 and town_locations_on \
					and (str(sd("_Town_Rando_RauruB", "")) in ["_Nabooru", "_New_Kasuto"]
					or str(sd("_Town_Rando_RutoB", "")) in ["_Nabooru", "_New_Kasuto"]) \
					and (str(iid).begins_with("_KEY") or pool_a.has(str(iid))):
				hi = 800
			if typ == 2:
				if pbag_max == 0:
					var total := 0
					var cnt := 0
					for pid in vanilla_pbags:
						var pver := int(item_ver.get(str(pid), 0))
						var xrow: Dictionary = CombatData.obj("ItmE0", pver)
						var xidx := int(xrow.get("xp_idx", -1))
						if xidx >= 0:
							# Rando_generate.gml:228 puts dl_XP back first: a file played
							# before must not change what a seed builds
							var xv2 := int(StatTables.DL_XP_DEFAULT[xidx])
							if xp_on:
								xv2 = int(gml_val(sd_map.get("_XP" + hex2(xidx)), xv2))
							if xv2:
								total += xv2
								cnt += 1
					if total and total >= cnt:
						var avg := _gm_round(float(total) / cnt)
						if avg:
							avg = maxi(150, avg)
							pbag_max = avg + 100
							pbag_min = avg - 100
				if pbag_max:
					lo = pbag_min
					hi = pbag_max
				else:
					lo = 350
					hi = 550
			elif typ == 3:
				lo = 300
				hi = 4000
			lo = maxi(1, lo)
			hi = maxi(lo + 100, hi)
			var v := clampi(_irandom(hi - lo) + lo, lo, hi)
			set_sd("_Map%d_Cost" % (1 + int(t == "_MAP2")), v)

# --------------------------------------------------- spell locations phase
## Rando_generate:846-961
func randomize_spell_locations() -> void:
	_srand(seed_val)
	var spells := spells_list.duplicate()
	var towns := towns_list.duplicate()
	if not item_locations_on:
		# the town JUMP left over stays in the list, so FAIRY picks from three
		var opts: Array = ["_Rauru", "_Ruto"]
		for sp: String in ["_JUMP", "_FAIRY"]:
			if sp == "_FAIRY":
				opts.append_array(["_Saria", "_Mido"])
			var tn := str(opts[_irandom(opts.size() - 1)])
			spells.erase(sp)
			towns.erase(tn)
			opts.erase(tn)
			set_sd(sp + "_Location", tn)
			set_sd(tn + "_Spell", sp)
		if quest_num == 2 and spells.has("_ENIGMA") and towns.has("_Bulblin"):
			var opts2: Array = towns.filter(func(t): return t != "_Bulblin")
			opts2.reverse()                                # collected from the end
			if opts2.size():
				var tn2 := str(opts2[_irandom(opts2.size() - 1)])
				spells.erase("_ENIGMA")
				towns.erase(tn2)
				set_sd("_ENIGMA_Location", tn2)
				set_sd(tn2 + "_Spell", "_ENIGMA")
	else:
		var tn3 := str(_choose(["_Rauru", "_Ruto", "_Saria", "_Mido",
			"_Darunia", "_New_Kasuto", "_Old_Kasuto"]))
		spells.erase("_JUMP")
		towns.erase(tn3)
		set_sd("_JUMP_Location", tn3)
		set_sd(tn3 + "_Spell", "_JUMP")
		if quest_num == 2 and _irandom(7) != 0:
			var sp2 := str(_choose(["_PROTECT", "_HEAL", "_FIRE", "_REFLECT",
				"_ENIGMA", "_THUNDER", "_SUMMON"]))
			spells.erase(sp2)
			towns.erase("_Bulblin")
			set_sd(sp2 + "_Location", "_Bulblin")
			set_sd("_Bulblin_Spell", sp2)
	_shuffle(spells)
	for i in range(spells.size() - 1, -1, -1):
		set_sd(str(spells[i]) + "_Location", towns[i])
		set_sd(str(towns[i]) + "_Spell", spells[i])

# ------------------------------------------------------ enemy randomizers
## Rando_randomize_enemies.gml (task #203 R4d). Pools/tiers/omits =
## data/rando_enemies.json (extract_rando_enemy.py). The method-1 candidate
## registry mirrors data_spawn_3a:47-66: every spawn whose OBJVER sits in a
## pool registers in the order GM loads the rooms (room_rows).
func randomize_enemies(spawn_db: Dictionary) -> void:
	if enemy_method == 0 and not enemy_hp_on and not enemy_damage_on:
		return
	var data = SceneLoader.load_json("res://data/rando_enemies.json")
	assert(not data.is_empty(), "rando_enemies.json missing")
	if enemy_method:
		# echo rows (:8-10; the runtime method gate + difficulty reads)
		set_sd("_Randomize_Enemy_Method", enemy_method)
		set_sd("_Randomize_Enemy_Difficulty", enemy_difficulty)
		_srand(seed_val)
		var pools: Dictionary = data.get("pools", {})
		var p1: Array = pools.get("1", [])
		var p2: Array = pools.get("2", [])
		var p3: Array = pools.get("3", [])
		var diff_table: Dictionary = data.get("difficulty", {})
		var omit := {}
		for r in data.get("omit_rooms", []):
			omit[str(r)] = true
		match enemy_method:
			1:
				# the registry walk (data_spawn_3a): dk = room + trig + 2-hex
				# per-trigger ordinal — the same composition main's populate
				# hook uses, so overlay keys equal runtime keys
				var reg_dk: Array = []
				var reg_objver := {}
				var reg_room := {}
				var rows_by := room_rows(spawn_db)
				for rmn in rows_by:
					var trig_ord := {}
					for srow in rows_by[rmn]:
						var trig := str(srow.get("trigger", "PRIO"))
						var dk := "%s_%s%02X" % [rmn, trig,
							int(trig_ord.get(trig, 0))]
						trig_ord[trig] = int(trig_ord.get(trig, 0)) + 1
						var ov := "%s%s" % [str(srow.get("obj", "")),
							hex2(int(srow.get("ver", 1)))]
						if p1.has(ov) or p2.has(ov) or p3.has(ov):
							reg_dk.append(dk)
							reg_objver[dk] = ov
							reg_room[dk] = rmn
				# candidate filter (:33-64): room omit (`_EnemyRandoOmit`
				# rm_data extras; the dm_spawn-level check has NO writer =
				# dead), the inert `_MazIs_` char-9 guard (:41, verbatim),
				# difficulty <= the setting (default tier 1)
				var a1: Array = []
				var a2: Array = []
				var a3: Array = []
				for dk in reg_dk:
					var ov := str(reg_objver[dk])
					var scene := str(reg_room[dk])
					if omit.has(scene):
						continue
					if scene.substr(0, 7) == "_MazIs_":
						var tail := scene.substr(8, 2)
						var hv := ("0x" + tail).hex_to_int() if tail != "" \
							and tail.is_valid_hex_number() else 0
						if hv >= 64:
							continue          # provably unreachable (guard inert)
					if int(diff_table.get(ov, 1)) > enemy_difficulty:
						continue
					if p1.has(ov):
						a1.append(dk)
					elif p2.has(ov):
						a2.append(dk)
					elif p3.has(ov):
						a3.append(dk)
				# 3 buckets shuffled independently (:65-103); bucket 3 only
				# under EnemySpawners, via GM's first-element comparison (:79)
				for bucket in [a1, a2, a3]:
					var b1: Array = bucket
					var front_b = b1[0] if b1.size() else null
					var front_3 = a3[0] if a3.size() else null
					if front_b == front_3 and not enemy_spawners_on:
						continue
					var b2 := b1.duplicate()
					_shuffle(b2)
					for j in b2.size():
						var dk1 := str(b1[j])
						var dk2 := str(b2[j])
						set_sd("_Randomize_Enemy_Spawn" + dk1
							+ "_Spawn_Datakey_Randomized", dk2)
						set_sd("_Randomize_Enemy_Spawn" + dk1
							+ "_OBJVER_Randomized", str(reg_objver[dk2]))
			2:
				# type<->type (:145-197): unique difficulty-filtered objvers
				# per pool; symmetric pair writes iterated size-1 DOWN to 0
				# (later pairs overwrite — NOT an involution, GM-verbatim)
				for pool in [p1, p2, p3]:
					var src: Array = pool
					var front_p = src[0] if src.size() else null
					var front_3b = p3[0] if p3.size() else null
					if front_p == front_3b and not enemy_spawners_on:
						continue
					var list1: Array = []
					for ov in src:
						if int(diff_table.get(str(ov), 1)) <= enemy_difficulty \
								and not list1.has(ov):
							list1.append(ov)
					if list1.size() >= 2:
						var list2 := list1.duplicate()
						_shuffle(list2)
						for j in range(list1.size() - 1, -1, -1):
							set_sd("_Randomize_Enemy_Type" + str(list1[j])
								+ "_OBJVER_Randomized", str(list2[j]))
							set_sd("_Randomize_Enemy_Type" + str(list2[j])
								+ "_OBJVER_Randomized", str(list1[j]))
	# HP jitter (:200-218): EVERY ladder index written (zeros stay 0) —
	# that is why the load apply has no fallback
	if enemy_hp_on:
		_srand(seed_val)
		for i in StatTables.DL_HP_DEFAULT.size():
			var v := int(StatTables.DL_HP_DEFAULT[i])
			if v:
				var v0 := maxi(_gm_round(v * 0.25), 1)
				v = maxi((v - v0) + _irandom(v0 * 2), 1)
			set_sd("_Enemy_HP" + hex2(i), v)
	# damage jitter (:219-244): ±10%, grid walked width-1..0 / height-1..0
	if enemy_damage_on:
		_srand(seed_val)
		for i in range(8, -1, -1):
			for j in range(15, -1, -1):
				var dv := CombatData.enemy_damage_default(j, i + 1)
				if dv:
					var d0 := maxi(_gm_round(dv * 0.1), 1)
					dv = maxi((dv - d0) + _irandom(d0 * 2), 1)
				set_sd("_Enemy_Damage" + hex2(i) + hex2(j), dv)


# --------------------------------------------------------- spell-cost phase
## Rando_randomize_spell_costs.gml — the LIVE arm is CASE 3 (:86-126; cases
## 1/2 are dead `switch (3)` branches). Columns 9..1 (col 0 skipped); costs
## forced strictly decreasing by ≥2 across MAG levels, clamped
## [2, min(_Rando_Cost_Max, col base)], rounded DOWN to even.
func randomize_spell_costs() -> void:
	_srand(seed_val)
	for i in range(9, 0, -1):
		var bit := 1 << (i - 1)
		var max_cost := mini(int(StatTables.SPELL_COST_RANDO_MAX.get(bit, 96)),
			int(StatTables.SPELL_COST_DEFAULT[i][0]))
		var val0 := max_cost
		for j in 9:
			var v1 := mini(int(StatTables.SPELL_COST_DEFAULT[i][j]), max_cost)
			var hi := v1 + _gm_round(v1 * 0.1)
			var lo := v1 - _gm_round(v1 * 0.25)
			var v := lo + _irandom(hi - lo)
			v = mini(v, val0 - (2 if j > 0 else 0))
			v = clampi(v, 2, max_cost)
			v = (v >> 1) << 1
			val0 = v
			set_sd("_Spell_Cost" + hex2(i) + hex2(j), v)


# -------------------------------------- R5 S3: dungeon tilesets + wall styles
## Rando_randomize_dungeon_tilesets.gml (735 lines; R5_STRUCTURAL_PLAN S3).
## Rows go into tileset_map = GM's dm_save_data_dungeon_tileset — its OWN
## sidecar file, loaded at runtime into f.dm_rando_dungeon_tileset (file_load
## :79-95), NEVER merged into f.dm_rando.

## bg id -> tileset name (extracted/meta/backgrounds.json). dl_list1 = the 7
## canonical dungeon tilesets (:5-11); dl_list2 adds the Alt pool + Cave
## (:14-22). Rows store the GM INT bg id (GM sidecar shape).
const TS_POOL_CANON: Array[int] = [15, 16, 17, 18, 19, 20, 21]
const TS_POOL_EXTRA: Array[int] = [23, 24, 25, 26, 27, 28, 29, 30, 6]
const BG_TS_NAME := {
	6: "ts_Cave01", 15: "ts_DungeonA01", 16: "ts_DungeonB01",
	17: "ts_DungeonC01", 18: "ts_DungeonD01", 19: "ts_DungeonE01",
	20: "ts_DungeonF01", 21: "ts_DungeonG01", 23: "ts_DungeonAlt01",
	24: "ts_DungeonAlt02", 25: "ts_DungeonAlt03", 26: "ts_DungeonAlt04",
	27: "ts_DungeonAlt05", 28: "ts_DungeonAlt06", 29: "ts_DungeonAlt07",
	30: "ts_DungeonAlt08"}

## WallStyle01_dm (tile_data_init.gml:796-837): `_TSRC_Shape<S|H|V>_Tile
## <section>_Wall<hex type>` -> base TSRC in ts_WallStyle01_01 (bg 36).
## Missing combos default 8 (_TSRC_DEF, :62); the bank offset (48 x
## irandom(4), :58-59) is added at synthesis time.
const WALL1_OFFSET := 48          # _Textures_Offset (:798)
const WALL1_TSRC := {
	"_TSRC_ShapeS_Tile0_Wall05": 3, "_TSRC_ShapeS_Tile0_Wall09": 1,
	"_TSRC_ShapeS_Tile0_Wall06": 2, "_TSRC_ShapeS_Tile0_Wall0A": 0,
	"_TSRC_ShapeS_Tile0_Wall01": 5, "_TSRC_ShapeS_Tile0_Wall02": 4,
	"_TSRC_ShapeS_Tile0_Wall04": 7, "_TSRC_ShapeS_Tile0_Wall08": 6,
	"_TSRC_ShapeS_Tile0_Wall10": 8,
	"_TSRC_ShapeH_Tile2_Wall05": 19, "_TSRC_ShapeH_Tile2_Wall09": 17,
	"_TSRC_ShapeH_Tile0_Wall06": 18, "_TSRC_ShapeH_Tile0_Wall0A": 16,
	"_TSRC_ShapeH_Tile2_Wall01": 21, "_TSRC_ShapeH_Tile0_Wall02": 20,
	"_TSRC_ShapeH_Tile0_Wall04": 25, "_TSRC_ShapeH_Tile1_Wall04": 26,
	"_TSRC_ShapeH_Tile2_Wall04": 27, "_TSRC_ShapeH_Tile0_Wall08": 22,
	"_TSRC_ShapeH_Tile1_Wall08": 23, "_TSRC_ShapeH_Tile2_Wall08": 24,
	"_TSRC_ShapeH_Tile0_Wall10": 28, "_TSRC_ShapeH_Tile1_Wall10": 29,
	"_TSRC_ShapeH_Tile2_Wall10": 30,
	"_TSRC_ShapeV_Tile2_Wall05": 35, "_TSRC_ShapeV_Tile0_Wall09": 33,
	"_TSRC_ShapeV_Tile2_Wall06": 34, "_TSRC_ShapeV_Tile0_Wall0A": 32,
	"_TSRC_ShapeV_Tile0_Wall01": 39, "_TSRC_ShapeV_Tile1_Wall01": 40,
	"_TSRC_ShapeV_Tile2_Wall01": 41, "_TSRC_ShapeV_Tile0_Wall02": 36,
	"_TSRC_ShapeV_Tile1_Wall02": 37, "_TSRC_ShapeV_Tile2_Wall02": 38,
	"_TSRC_ShapeV_Tile2_Wall04": 43, "_TSRC_ShapeV_Tile0_Wall08": 42,
	"_TSRC_ShapeV_Tile0_Wall10": 44, "_TSRC_ShapeV_Tile1_Wall10": 45,
	"_TSRC_ShapeV_Tile2_Wall10": 46}

## WallStyle02_dm (tile_data_init.gml:727-795): `_TSRC[_Thin]_Part<hex>
## _Wall<hex type>` -> (sheet << 8) | tsrc, sheets re-keyed from GM's
## dl_tileset indexes of bgs 12/13/14 to WALL2_SHEETS indexes 0/1/2, +1 in the grid (bg 35
## ts_SolidColors01_8x8 is registered but UNUSED in the GM table). Missing
## combos read 0 = the cell stays unstyled (GM val() default).
const WALL2_SHEETS: Array[String] = ["ts_Man_made_6a_WRB",
	"ts_Man_made_7a_WRB", "ts_Man_made_8a_HMS"]
const WALL2_TSRC := {
	"_TSRC_Thin_Part00_Wall05": (1 << 8) | 184,
	"_TSRC_Thin_Part00_Wall09": (1 << 8) | 186,
	"_TSRC_Thin_Part00_Wall06": (1 << 8) | 185,
	"_TSRC_Thin_Part00_Wall0A": (1 << 8) | 187,
	"_TSRC_Thin_Part00_Wall01": (1 << 8) | 191,
	"_TSRC_Thin_Part00_Wall02": (1 << 8) | 189,
	"_TSRC_Thin_Part00_Wall04": (1 << 8) | 188,
	"_TSRC_Thin_Part00_Wall08": (1 << 8) | 190,
	"_TSRC_Thin_Part00_Wall10": (1 << 8) | 207,
	"_TSRC_Thin_Part01_Wall05": (2 << 8) | 233,
	"_TSRC_Thin_Part01_Wall09": (2 << 8) | 233,
	"_TSRC_Thin_Part01_Wall01": (2 << 8) | 233,
	"_TSRC_Thin_Part01_Wall04": (2 << 8) | 249,
	"_TSRC_Thin_Part01_Wall08": (2 << 8) | 249,
	"_TSRC_Thin_Part01_Wall10": (2 << 8) | 249,
	"_TSRC_Thin_Part02_Wall06": (2 << 8) | 232,
	"_TSRC_Thin_Part02_Wall0A": (2 << 8) | 232,
	"_TSRC_Thin_Part02_Wall02": (2 << 8) | 232,
	"_TSRC_Thin_Part02_Wall04": (2 << 8) | 248,
	"_TSRC_Thin_Part02_Wall08": (2 << 8) | 248,
	"_TSRC_Thin_Part02_Wall10": (2 << 8) | 248,
	"_TSRC_Thin_Part03_Wall04": (2 << 8) | 207,
	"_TSRC_Thin_Part03_Wall08": (2 << 8) | 207,
	"_TSRC_Thin_Part03_Wall10": (2 << 8) | 207,
	"_TSRC_Thin_Part04_Wall05": (2 << 8) | 222,
	"_TSRC_Thin_Part04_Wall06": (2 << 8) | 222,
	"_TSRC_Thin_Part04_Wall01": (2 << 8) | 222,
	"_TSRC_Thin_Part04_Wall02": (2 << 8) | 222,
	"_TSRC_Thin_Part04_Wall04": (2 << 8) | 222,
	"_TSRC_Thin_Part04_Wall10": (2 << 8) | 222,
	"_TSRC_Thin_Part08_Wall09": (2 << 8) | 206,
	"_TSRC_Thin_Part08_Wall0A": (2 << 8) | 206,
	"_TSRC_Thin_Part08_Wall01": (2 << 8) | 206,
	"_TSRC_Thin_Part08_Wall02": (2 << 8) | 206,
	"_TSRC_Thin_Part08_Wall08": (2 << 8) | 206,
	"_TSRC_Thin_Part08_Wall10": (2 << 8) | 206,
	"_TSRC_Thin_Part0C_Wall01": (2 << 8) | 223,
	"_TSRC_Thin_Part0C_Wall02": (2 << 8) | 223,
	"_TSRC_Thin_Part0C_Wall10": (2 << 8) | 223,
	"_TSRC_Part05_Wall05": (2 << 8) | 219, "_TSRC_Part05_Wall01": (2 << 8) | 219,
	"_TSRC_Part05_Wall04": (2 << 8) | 219, "_TSRC_Part05_Wall10": (2 << 8) | 251,
	"_TSRC_Part09_Wall09": (2 << 8) | 203, "_TSRC_Part09_Wall01": (2 << 8) | 203,
	"_TSRC_Part09_Wall08": (2 << 8) | 203, "_TSRC_Part09_Wall10": (2 << 8) | 235,
	"_TSRC_Part06_Wall06": (2 << 8) | 218, "_TSRC_Part06_Wall02": (2 << 8) | 218,
	"_TSRC_Part06_Wall04": (2 << 8) | 218, "_TSRC_Part06_Wall10": (2 << 8) | 250,
	"_TSRC_Part0A_Wall0A": (2 << 8) | 202, "_TSRC_Part0A_Wall02": (2 << 8) | 202,
	"_TSRC_Part0A_Wall08": (2 << 8) | 202, "_TSRC_Part0A_Wall10": (2 << 8) | 234,
	"_TSRC_Part01_Wall01": (1 << 8) | 217, "_TSRC_Part01_Wall10": (1 << 8) | 217,
	"_TSRC_Part02_Wall02": (1 << 8) | 216, "_TSRC_Part02_Wall10": (1 << 8) | 216,
	"_TSRC_Part04_Wall04": (1 << 8) | 214, "_TSRC_Part04_Wall10": (1 << 8) | 214,
	"_TSRC_Part08_Wall08": (1 << 8) | 209, "_TSRC_Part08_Wall10": (1 << 8) | 209,
	"_TSRC_Part10_Wall10": (0 << 8) | 234}

## data/wall_data.json — extract_wall_data.py's offline twin of the
## set_rm_data_1a:83-266 wall census (grid codes, FGWALL bounds, marker
## layer names) the GM generator otherwise parses from disk per run.
static var _wall_db := {}
static var _wall_db_loaded := false
static func wall_db() -> Dictionary:
	if not _wall_db_loaded:
		_wall_db_loaded = true
		var f := ModFiles.open("res://data/wall_data.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_wall_db = d
	return _wall_db


## The full script (:1-735). One RNG stream seeded once (:3) covers the
## head shuffle AND both wall-style passes — no re-seed between (GM-true).
## The user's own pictures (:24-46, custom_dungeon_graphics) all take part and fill up with the first of the
## shuffled pool to seven; their rows hold the file's name, where GM has the number the picture got at this
## start. WallStyle01/02Tiles_MAIN are constants 1 (g_Create:106-107), so both style gates are always live.
func randomize_dungeon_tilesets() -> void:
	_srand(seed_val)                              # :3
	var list1 := TS_POOL_CANON.duplicate()
	var list2: Array = []
	list2.append_array(TS_POOL_CANON)             # :12-13 (copy)
	list2.append_array(TS_POOL_EXTRA)             # :14-22
	var own: Array = TileDB.custom_dungeons().map(func(f: String) -> String: return f.get_file())
	if not own.is_empty():
		_shuffle(list2)                           # :38
		own.append_array(list2.slice(0, list1.size() - own.size()))   # :39-43
		list2 = own
	_shuffle(list2)                               # :47
	for i in range(list1.size() - 1, -1, -1):     # :48-54 (descending, GM)
		tileset_map["_Rando_Tileset_" + str(BG_TS_NAME[list1[i]])] = list2[i]
	# ---- wall styles (:55-735) --------------------------------------------
	var texture_idx := _irandom(4)                # :58
	var ts_offset := WALL1_OFFSET * texture_idx   # :59
	var areas := ["_PalcA_", "_PalcB_", "_PalcC_", "_PalcD_", "_PalcE_",
		"_PalcF_", "_PalcG_"]                     # :65-66
	if _irandom(list2.size()) < list1.size():     # :90 — 7/17 odds
		var area: String = areas[_irandom(areas.size() - 1)]      # :92
		areas.erase(area)                         # :93
		_wall_style1(area, ts_offset)
	if _irandom(list2.size()) < list1.size():     # :361 — same odds, 2nd area
		var area2: String = areas[_irandom(areas.size() - 1)]     # :363
		areas.erase(area2)
		_wall_style2(area2)


## GM string_lettersdigits("_PalcA_") -> "PalcA"; files "<area>_NNN" 0..255.
static func _area_files(area: String) -> Array[String]:
	var aname := area.replace("_", "")
	var out: Array[String] = []
	for i in 256:
		out.append("%s_%03d" % [aname, i])
	return out


## Style-01 (:119-359): random S/H/V wall pieces from the ts_WallStyle01_01
## bank. Cells store (sheet << 8) | (base tsrc + bank offset). "sheets" names
## the sheets; number 0 stays empty, because a cell of 0 means "not restyled"
## and tile 0 of a sheet is a tile like any other.
func _wall_style1(area: String, ts_offset: int) -> void:
	var db := wall_db()
	for fname in _area_files(area):               # :123 (missing file -> skip,
		var wd: Dictionary = db.get(fname, {})    #  no RNG consumed, :149-151)
		if wd.is_empty():
			continue
		var w := int(wd["w"])
		var h := int(wd["h"])
		var grid := Marshalls.base64_to_raw(str(wd["grid"]))
		var newg := PackedInt32Array()
		newg.resize(w * h)
		for layer in wd.get("layers", []):        # :250 markers
			tileset_map["_WallStyle01" + fname + str(layer)] = 1
		for j in range(int(wd["yt"]), int(wd["yb"])):       # :271-356
			for k in range(int(wd["xl"]), int(wd["xr"])):
				var wt := int(grid[j * w + k])
				if wt == 0 or newg[j * w + k]:
					continue
				var shape := "S"                  # :278
				if _irandom(15):                  # :279 — 15/16 tries H/V
					if _irandom(1) and w > k + 1 and grid[j * w + k + 1] \
							and not newg[j * w + k + 1]:
						shape = "H"               # :281-284
					elif h > j + 1 and grid[(j + 1) * w + k] \
							and not newg[(j + 1) * w + k]:
						shape = "V"               # :285-288
				var base := 1 if shape == "S" else 2        # :294/:298/:310
				var ext := 0                      # :300-320 (up to 2 more)
				if shape == "H":
					for m in range(2, 4):
						if w <= k + m or not grid[j * w + k + m] \
								or newg[j * w + k + m]:
							break
						ext += 1
				elif shape == "V":
					for m in range(2, 4):
						if h <= j + m or not grid[(j + m) * w + k] \
								or newg[(j + m) * w + k]:
							break
						ext += 1
				var length := base + _irandom(ext)          # :322
				for m in length:                  # :323-353
					var sec := "0" if m == 0 else ("2" if m == length - 1 else "1")
					var p := m if shape == "H" else 0
					var q := m if shape == "V" else 0
					var wt2 := int(grid[(j + q) * w + k + p])       # :349
					var tsrc := int(WALL1_TSRC.get("_TSRC_Shape%s_Tile%s_Wall%s"
						% [shape, sec, hex2(wt2)], 8))              # :350
					newg[(j + q) * w + k + p] = 256 | (tsrc + ts_offset)   # :351-352
		tileset_map["_WallStyle01" + fname] = {"w": w, "h": h,
			"sheets": ["", "ts_WallStyle01_01"], "cells": Array(newg)}  # :357


## Style-02 (:394-709): random rectangular blocks (2-5 rolled, greedily
## grown cols-first vs rows-first, larger area wins) restyled from the
## WALL2_TSRC part table.
func _wall_style2(area: String) -> void:
	var db := wall_db()
	for fname in _area_files(area):
		var wd: Dictionary = db.get(fname, {})
		if wd.is_empty():
			continue
		var w := int(wd["w"])
		var h := int(wd["h"])
		var grid := Marshalls.base64_to_raw(str(wd["grid"]))
		var newg := PackedInt32Array()
		newg.resize(w * h)
		for layer in wd.get("layers", []):        # :521 markers
			tileset_map["_WallStyle02" + fname + str(layer)] = 1
		for j in range(int(wd["yt"]), int(wd["yb"])):       # :541-706
			for k in range(int(wd["xl"]), int(wd["xr"])):
				if int(grid[j * w + k]) == 0 or newg[j * w + k]:
					continue
				var roll_c := _irandom(3) + 2     # :548-549
				var roll_r := _irandom(3) + 2
				# candidate 1: cols along row j first, then rows (:550-578)
				var clms1 := 0
				for q in roll_c:
					if w <= k + q or not grid[j * w + k + q] \
							or newg[j * w + k + q]:
						break
					if q and grid[j * w + k + q] & 2:
						break
					clms1 = q + 1
				var rows1 := 0
				for p in roll_r:
					var rgt := (j + p) * w + k + clms1 - 1
					var lft := (j + p) * w + k
					if h <= j + p or not grid[rgt] or newg[rgt] \
							or not grid[lft] or newg[lft]:
						break
					if p and (grid[rgt] & 8 or grid[lft] & 8):
						break
					rows1 = p + 1
				# candidate 2: rows down column k first, then cols (:579-607)
				var rows2 := 0
				for p in roll_r:
					if h <= j + p or not grid[(j + p) * w + k] \
							or newg[(j + p) * w + k]:
						break
					if p and grid[(j + p) * w + k] & 8:
						break
					rows2 = p + 1
				var clms2 := 0
				for q in roll_c:
					var bot := (j + rows2 - 1) * w + k + q
					var top := j * w + k + q
					if w <= k + q or not grid[bot] or newg[bot] \
							or not grid[top] or newg[top]:
						break
					if q and (grid[bot] & 2 or grid[top] & 2):
						break
					clms2 = q + 1
				var bc: int
				var br: int
				if clms1 * rows1 > clms2 * rows2:           # :608-617
					bc = clms1
					br = rows1
				else:
					bc = clms2
					br = rows2
				var thin := "_Thin" if (bc == 1 or br == 1) else ""  # :618-622
				for p in br:                      # :624-703
					for q in bc:
						var part := _ws2_part(q, p, bc, br)
						var key := "_TSRC%s_Part%s_Wall%s" % [thin,
							hex2(part), hex2(int(grid[(j + p) * w + k + q]))]
						newg[(j + p) * w + k + q] = 256 + int(WALL2_TSRC[key]) if WALL2_TSRC.has(key) else 0
		tileset_map["_WallStyle02" + fname] = {"w": w, "h": h,
			"sheets": [""] + WALL2_SHEETS, "cells": Array(newg)}   # :707


## Part-number edge mask (:629-698): 1=R 2=L 4=B 8=T, 0 single, 3/12 thin
## mid, 5/6/9/10 corners, 16 interior.
static func _ws2_part(q: int, p: int, bc: int, br: int) -> int:
	if bc == 1 and br == 1:
		return 0
	if bc == 1:
		return 8 if p == 0 else (4 if p == br - 1 else 12)
	if br == 1:
		return 2 if q == 0 else (1 if q == bc - 1 else 3)
	if q == bc - 1 and p == br - 1:
		return 5
	if q == bc - 1 and p == 0:
		return 9
	if q == 0 and p == br - 1:
		return 6
	if q == 0 and p == 0:
		return 10
	if q == bc - 1:
		return 1
	if q == 0:
		return 2
	if p == br - 1:
		return 4
	if p == 0:
		return 8
	return 16


# -------------------- R5 S4: dungeon locations + boss (Rando_generate :363-838)
## The 7 shuffle-list palaces (:377-384; PalcH/Dragmire is cased in the
## switches but NOT in the list). "boss" = the crystal room (authored
## uniformly per palace file: `_Boss_Scene_Name` = rm, its EXL0 exit
## "<scene>20" = `_Boss_Scene_Entrance_Exit`, its EXR0 exit "<scene>10" =
## `_Boss_Dungeon_Exit_Name`; EXR0=16/EXL0=32, RoomData_Create:357-373).
## Room keys are the PORT spawn_db dialect (non-padded hex).
const DUNGEONS: Array[Dictionary] = [
	{"name": "_Parapa_Palace", "area": "_PalcA_", "num": 1, "boss": "_PalcA_D"},
	{"name": "_Midoro_Palace", "area": "_PalcB_", "num": 2, "boss": "_PalcB_14"},
	{"name": "_Island_Palace", "area": "_PalcC_", "num": 3, "boss": "_PalcC_E"},
	{"name": "_Maze_Island_Palace", "area": "_PalcD_", "num": 4, "boss": "_PalcD_D"},
	{"name": "_Palace_On_The_Sea", "area": "_PalcE_", "num": 5, "boss": "_PalcE_6"},
	{"name": "_Three_Eye_Rock_Palace", "area": "_PalcF_", "num": 6, "boss": "_PalcF_16"},
	{"name": "_Great_Palace", "area": "_PalcG_", "num": 7, "boss": "_PalcG_36"},
]

## GM hex_str: uppercase hex padded to EVEN length (owrc 15460 -> "3C64").
static func hex_even(n: int) -> String:
	var s := "%X" % n
	return ("0" + s) if (s.length() & 1) else s

static var _ow_world_cache := {}
static func ow_world_db() -> Dictionary:
	if _ow_world_cache.is_empty():
		var f := ModFiles.open("res://data/ow_world.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_ow_world_cache = d
	return _ow_world_cache

## Palace OW cells from ow_world.json: dungeon name -> {owrc, access_rm,
## access_room, entrance}. owrc = (row << 8) | col (GM pcrc packing,
## update_change_room_1a:80-81); "entrance" = the first access_rm exit =
## GM's `_Dungeon_Entrance<num>` (the OW-side exit into the palace).
## An adventure can lead further ways into a palace, which come behind its own on the map, and a cave can share its tile.
static func _palace_cells() -> Dictionary:
	var out := {}
	var cells: Dictionary = ow_world_db().get("cells", {})
	for k in cells:
		var wc: Dictionary = cells[k]
		var acc: Array = wc.get("access_rm", [])
		var first := ""
		for a in acc:
			if str(a).begins_with("_Palc"):
				first = str(a)
				break
		if first == "":
			continue
		var area := first.substr(0, 7)                # "_PalcA_"
		var p := str(k).split(",")
		var owrc := (int(p[1]) << 8) | int(p[0])
		for d in DUNGEONS:
			if str(d.area) == area and not out.has(str(d.name)):
				out[str(d.name)] = {"owrc": owrc, "access_rm": acc,
					"access_room": wc.get("access_room", []),
					"entrance": first}
	return out

func _dungeon_by_name(n: String) -> Dictionary:
	for d in DUNGEONS:
		if str(d.name) == n:
			return d
	return DUNGEONS[0]

## Authored goto of an exit, from spawn_db (GM reads g.dm_rm's STATIC
## `_goto_reen` — NOT the overlay — at :481/:642/:684 etc.).
static func _exit_goto(spawn_db: Dictionary, exit_name: String) -> String:
	var rm := exit_name.substr(0, exit_name.length() - 2)
	for x in spawn_db.get("rooms", {}).get(rm, {}).get("exits", []):
		if str(x.get("name", "")) == exit_name:
			return str(x.get("goto", ""))
	return ""


## rm_data_init_Palc_G.gml:1412, the way out of the end game (to _WestA_0000)
const RANDO_SAFE := "_PalcG_3600"


## Is this way out of a palace's area one of the palace itself, whose tile is `home`? In the original all are, and they come out on
## that tile, but for the one behind the last boss, which leads to a room (:542). An adventure can lead more of them out: to a cave
## of its own, to another place on the map, into a room. Those stay what they are. It can also put Link beside the palace instead of
## on it, by up to two tiles as the original does elsewhere: unless a cave leads in by that door, that is still the palace.
## `lands`: where he comes out by a door (ow_exit_table.json). `caves`: the doors by which another tile than the palace's leads in.
static func _is_of_the_palace(x: Dictionary, home: Vector2i, lands: Dictionary, caves: Dictionary) -> bool:
	if not _goto_is_ow(str(x.get("goto", ""))):
		return str(x.name) == str(DUNGEONS[6].boss) + "10"
	var at = lands.get(str(x.name))
	if at == null:
		return false
	var off := (Vector2i(int(at[0]), int(at[1])) - home).abs()
	return off == Vector2i.ZERO or maxi(off.x, off.y) <= 2 and not caves.has(str(x.name))


## S4a (:363-568): palace <-> OW-location shuffle. The palace INTERIORS
## stay; identity/OWRC/exit wiring moves. RANDO_SAFE exits keep theirs (:531).
func randomize_dungeon_locations(spawn_db: Dictionary) -> void:
	_srand(seed_val)                                       # :376
	var order := DUNGEONS.duplicate()
	var shuffled := DUNGEONS.duplicate()
	_shuffle(shuffled)                                     # :386
	var pc := _palace_cells()
	var lands: Dictionary = SceneLoader.load_json("res://data/ow_exit_table.json").get("exits", {})
	var own := pc.values().map(func(c: Dictionary) -> int: return c.owrc)
	var caves := {}
	for k: String in ow_world_db().get("cells", {}):
		var p := k.split(",")
		if not (int(p[1]) << 8 | int(p[0])) in own:
			for a in ow_world_db().cells[k].get("access_rm", []):
				caves[str(a)] = true
	for i in order.size():
		var d1: Dictionary = order[i]                      # canonical slot
		var d2: Dictionary = shuffled[i]                   # content now here
		set_sd("_Dungeon_Rando" + str(d2.name) + "A", str(d1.name))   # :476
		set_sd("_Dungeon_Rando" + str(d1.name) + "B", str(d2.name))   # :477
		if str(d1.name) == str(d2.name):                   # :478
			continue
		var c1: Dictionary = pc.get(str(d1.name), {})
		var c2: Dictionary = pc.get(str(d2.name), {})
		var owrc1 := int(c1.get("owrc", -1))
		var owrc2 := int(c2.get("owrc", -1))
		var ent2 := str(c2.get("entrance", ""))            # :480-481
		# per-room identity rows for area2 (:482-494; `_Dungeon_Name` is
		# WRITE-ONLY in GM — kept for GM row shape)
		for rm in spawn_db.get("rooms", {}):
			if not str(rm).begins_with(str(d2.area)):
				continue
			set_sd(str(rm) + "_Dungeon_Name", str(d1.name))
			if ent2 != "":
				set_sd(str(rm) + "_Dungeon_Entrance", ent2)
			set_sd(str(rm) + "_OWRC", owrc1)
		# OW hole rewires (:495-509): owrc1's cell now opens into area2.
		# Port slots 0..3 = move_dir bits R=1/L=2/D=4/U=8 (main._DIR_SLOT);
		# GM stores at the ^12-FLIPPED bit for vertical dirs (:503-507).
		# :501 wants both exits; every palace of the original has all four. In an adventure some sides can be shut: those of
		# the place count, or nobody gets in there, and where area2 has no door for a side it is its first one.
		var acc1: Array = c1.get("access_rm", [])
		var acc2: Array = c2.get("access_rm", [])
		for j in 4:
			var side: int = [0, 1, 3, 2][j]
			var e3 = acc1[side] if side < acc1.size() else null
			var e4 = acc2[j] if j < acc2.size() else null
			if not str(e3).begins_with(str(d1.area)) or ent2 == "":
				continue
			set_sd("%s%s_Exit" % [hex_even(owrc1), "%02X" % (1 << side)],
				str(e4) if str(e4).begins_with(str(d2.area)) else ent2)
		# interior entrance exits of area2 (:510-537): every exit whose goto
		# leaves the area (the data_exit:106-112 census rule) returns to
		# owrc1's OW cell now, but for those that an adventure has added
		for rm in spawn_db.get("rooms", {}):
			if not str(rm).begins_with(str(d2.area)):
				continue
			for x in spawn_db.rooms[rm].get("exits", []):
				var g := str(x.get("goto", ""))
				if g == "" or (g != "OW" and g.substr(0, 7) == str(d2.area)) \
						or str(x.name) == RANDO_SAFE \
						or not _is_of_the_palace(x, Vector2i(owrc2 & 255, owrc2 >> 8), lands, caves):
					continue
				set_sd(str(x.name) + "_goto_reen", "_OvrwA_" + hex_even(owrc1))
				set_sd(str(x.name) + "_OWRC", owrc1)       # :533-534
		# GP special (:538-548): the palace at the GP location inherits the
		# GP boss exit's onward wiring (both directions)
		if str(d1.name) == "_Great_Palace":
			var gp_ex := str(_dungeon_by_name("_Great_Palace").boss) + "10"
			var ex2 := str(d2.boss) + "10"
			var ex3 := _exit_goto(spawn_db, gp_ex)         # :542 (authored goto)
			if ex3 != "" and ex3 != "OW":
				set_sd(ex2 + "_goto_reen", ex3)            # :545
				set_sd(ex3 + "_goto_reen", ex2)            # :546


## S4b (:569-838): boss-arena shuffle over the 6 non-GP palaces. a =
## location identity (chains on S4a via the sd val-default :600-608), b =
## the canonical slot, c = the arena that replaces b's.
func randomize_dungeon_boss(spawn_db: Dictionary) -> void:
	_srand(seed_val)                                       # :582
	var blist: Array = DUNGEONS.slice(0, 6)                # :586-592
	var alist: Array = []
	for d in blist:                                        # :595-609
		alist.append(_dungeon_by_name(str(sd(
			"_Dungeon_Rando" + str(d.name) + "A", str(d.name)))))
	var clist: Array = blist.duplicate()
	_shuffle(clist)                                        # :611
	var pc := _palace_cells()
	var pal_stash := {}                                    # :593-594 (_dm_palette;
	                                                       # _dm_music is DEAD in GM)
	for i in blist.size():
		var da: Dictionary = alist[i]
		var db: Dictionary = blist[i]
		var dc: Dictionary = clist[i]
		var a_scene := str(da.boss)
		var b_scene := str(db.boss)
		var c_scene := str(dc.boss)
		if c_scene == b_scene:                             # :748
			continue
		# identity + reverse-lookup rows (:750-758; several are WRITE-ONLY
		# in GM — kept for row shape; `<c>_Normal` is the LIVE reskin key)
		set_sd(b_scene + "_Overworld_Dungeon_Name", str(da.name))
		set_sd(c_scene + "_Overworld_Dungeon_Name", str(da.name))
		set_sd("_Boss_Scene_Name" + b_scene + "_Randomized", c_scene)
		set_sd("_Boss_Scene_Name" + c_scene + "_Normal", b_scene)
		set_sd("_Dungeon" + hex2(int(dc.num)) + "_Dungeon_Num", int(db.num))
		set_sd(c_scene + "_Dungeon_Num", int(db.num))
		set_sd(c_scene + "_Dungeon_Area", str(db.area))
		set_sd(c_scene + "_Scene_Name", b_scene)
		set_sd(c_scene + "_Map_Area_Name",                 # :758
			str(db.name).replace("Three_", "3-").replace("_", " ").strip_edges().to_upper())
		var ent := str(pc.get(str(db.name), {}).get("entrance", ""))
		if ent != "":                                      # :759-764
			set_sd(c_scene + "_Dungeon_Entrance", ent)
		# a_owrc: overlay-beats-static (:663-664) — S4a's `<a_scene>_OWRC`
		# row wins over a's own palace cell
		var a_owrc := int(sd(a_scene + "_OWRC",
			int(pc.get(str(da.name), {}).get("owrc", -1))))
		# exit splices (Rando_generate.gml:1162-1182). a_ex1b = the a-slot boss
		# exit's AUTHORED goto (dm_rm :1019-1023, not the overlay): for the six
		# palaces the palace's own cell, `_OvrwA_3C64` and so on in the shipped
		# scene_data ("OW" here). :1165-1168 takes that cell, whatever S4a did to
		# a's own rooms.
		var a_ex1a := a_scene + "10"
		var c_ex1a := c_scene + "10"
		var a_ex1b := _exit_goto(spawn_db, a_ex1a)
		if a_ex1b == "OW" or a_ex1b == "":                 # :771-776
			var cell := int(pc.get(str(da.name), {}).get("owrc", -1))
			set_sd(c_ex1a + "_OWRC", cell)
			set_sd(c_ex1a + "_goto_reen", "_OvrwA_" + hex_even(cell))  # :781
		else:
			set_sd(a_ex1b + "_goto_reen", c_ex1a)          # :779
			set_sd(c_ex1a + "_goto_reen", a_ex1b)          # :781
		var c_ex2a := c_scene + "20"
		var b_ex2b := _exit_goto(spawn_db, b_scene + "20") # :697-703
		if b_ex2b != "" and b_ex2b != "OW":
			set_sd(c_ex2a + "_goto_reen", b_ex2b)          # :782
			set_sd(b_ex2b + "_goto_reen", c_ex2a)          # :783
		# music (:784-788): c's arena plays b's authored room theme
		var mdb: Dictionary = SceneLoader.load_json("res://data/music.json")
		var theme := str(mdb.get("rooms", {}).get(b_scene, ""))
		if theme != "":
			set_sd(c_scene + "_Music", theme)
		# palette re-key (:1191-1197, :1250-1261): c's arena wears b's whole
		# palette, b's file with b's palace colours over it
		pal_stash[c_scene] = {"tile": room_file(spawn_db, b_scene, quest_num),
			"area": str(db.area)}
		# `<c>_Palette` (:795-804) SKIPPED: write-only in GM + needs the
		# authored scene-palette table (recorded deviation)
		set_sd(c_scene + "_OWRC", a_owrc)                  # :805
	for k in pal_stash:                                    # :819-827 second pass
		set_sd("_Palette_Rando" + str(k), pal_stash[k])


## R5 S5 authored rows (rm_data_init_Town_A/B) baked by
## scripts/extract_town_rando.py: per town end_left/end_right, backside A-D,
## fasttravel A-B, owrc (== the OW data file's `_OWRC_<town>01` rows,
## Overworld_init_data:25-34), plus the `_Rando_LandLocked` room list.
static var _town_db_cache := {}
static func town_db() -> Dictionary:
	if _town_db_cache.is_empty():
		var f := ModFiles.open("res://data/town_rando.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_town_db_cache = d
	return _town_db_cache


## "" = GM undefined; "OW"/"_OvrwA_*" = GM's `_OvrwA_` static-goto class
## (data_exit:96-104 derives `_OvrwA_<owrc>` for goto-0 exits — the port
## spawn_db bakes those as "OW"; recorded dialect).
static func _goto_is_ow(g: String) -> bool:
	return g == "OW" or g.begins_with("_OvrwA_")


## R5 S5 (Rando_randomize_town_locations.gml, 553 lines): 8-town pair
## shuffle over the OW locations. Town interiors stay; the door/backside/
## end-exit wiring and the OW cell rows move. `_map_area_name1/2`
## (:124-125) are dead locals (dropped, recorded).
func randomize_town_locations(spawn_db: Dictionary) -> void:
	_srand(seed_val)                                       # :19
	var tl: Array = ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru",
		"_Darunia", "_New_Kasuto", "_Old_Kasuto"]          # :21-28 (NO _Bulblin)
	var t2l: Array = tl.duplicate()
	_shuffle(t2l)                                          # :30
	var tdb := town_db()
	var towns: Dictionary = tdb.get("towns", {})
	var landlocked: Array = tdb.get("landlocked", [])
	var fq := "_FileName_Quest%02X" % quest_num
	for i in tl.size():
		var t1 := str(tl[i])                               # location slot
		var t2 := str(t2l[i])                              # town living there now
		set_sd("_Town_Rando" + t2 + "A", t1)               # :48
		set_sd("_Town_Rando" + t1 + "B", t2)               # :49
		if t1 == t2:                                       # :51
			continue
		var d1: Dictionary = towns.get(t1, {})
		var d2: Dictionary = towns.get(t2, {})
		var owrc1 := int(d1.get("owrc", 32896))            # :54-86 (default $8080)
		print("RANDO town %s inhabits %s's location" % [t2, t1])  # :534 (DEBUG)
		# ---- (1) FASTTRAVEL (:126-186): t2's marked town door re-networks to
		# t1's basement lift; a slot with no basement (the Kasutos) closes it
		var ft1b = d1.get("fasttravel", {}).get("B")
		var ft2a = d2.get("fasttravel", {}).get("A")
		if ft2a != null:
			if ft1b != null:
				set_sd(str(ft2a) + "_goto_reen", str(ft1b))    # :178
				set_sd(str(ft1b) + "_goto_reen", str(ft2a))    # :179
				set_sd(str(ft2a) + "_Open", 1)                 # :180
			else:
				set_sd(str(ft2a) + "_Open", 0)                 # :184
		# ---- (2) BACKSIDE (:187-361): only when ALL EIGHT rows exist (:276)
		var b1: Dictionary = d1.get("backside", {})
		var b2: Dictionary = d2.get("backside", {})
		if b1.size() == 4 and b2.size() == 4:
			var e1b := str(b1["B"])
			var e1c := str(b1["C"])
			var e1d := str(b1["D"])
			var e2a := str(b2["A"])
			var e2b := str(b2["B"])
			var e2c := str(b2["C"])
			var e2d := str(b2["D"])
			var v1 := e1d != e1b and e1d != e1c            # :278 !isVal(D, B, C)
			var v2 := e2d != e2b and e2d != e2c            # :279
			if v1 != v2:                                   # :280 street-FILE swap
				# base = 2b's street room CURRENT quest file (GM statics
				# :282-287; no town street is in quest2_files.json so the
				# quest-2 base == quest-1)
				var rm2 := e2b.substr(0, e2b.length() - 2)
				var file2 := str(spawn_db.get("rooms", {}).get(rm2, {}).get("tile", ""))
				if file2 != "":
					var fname := "TownA_086" if v1 else "TownA_066"  # :291-296
					match file2:                                    # :298-334
						"TownA_064":
							if v1: fname = "TownA_065"
						"TownA_065":
							if not v1: fname = "TownA_064"
						"TownA_089":
							if v1: fname = "TownA_086"
						"TownA_086":
							if not v1: fname = "TownA_069"
						"TownA_066":
							if v1: fname = "TownA_086"
						"TownA_069":
							if v1: fname = "TownA_086"
					set_sd(rm2 + fq, fname)                     # :338
					print("RANDO town street %s: %s -> %s" % [rm2, file2, fname])
			if v1:                                         # :345-359 dir splice
				var dir1 := e1d.substr(e1d.length() - 2, 1).hex_to_int()  # :346
				var dir2 := e2c.substr(e2c.length() - 2, 1).hex_to_int()  # :347
				if (dir1 & 3) and dir1 == dir2:            # :348 4-way
					set_sd(e2a + "_goto_reen", e2c)
					set_sd(e2c + "_goto_reen", e2a)
					set_sd(e2b + "_goto_reen", e1d)
					set_sd(e1d + "_goto_reen", e2b)
				else:                                      # :356 2-way
					set_sd(e2c + "_goto_reen", e1d)
					set_sd(e1d + "_goto_reen", e2c)
				set_sd(e2a + "_Open", 1)                   # :360
		# ---- (3) end-exit reads (:363-429): the exits + their AUTHORED gotos
		var n1a := str(d1.get("end_right", ""))
		var n1c := str(d1.get("end_left", ""))
		var n2a := str(d2.get("end_right", ""))
		var n2c := str(d2.get("end_left", ""))
		var n1b := _exit_goto(spawn_db, n1a) if n1a != "" else ""
		var n1d := _exit_goto(spawn_db, n1c) if n1c != "" else ""
		# NEW-KASUTO special (:420-429): its right-end room gets the open
		# variant street file (the wall to the magic town falls)
		if t2 == "_New_Kasuto" and n2a != "":
			var rm2a := n2a.substr(0, n2a.length() - 2)
			set_sd(rm2a + fq, "TownA_028")
		# ---- (4) OW cell rewires (:462-490): t1's cell opens into t2. RAW
		# dir bits (NO ^12 flip — GM's own palace/town asymmetry). Dirs 1/4
		# prefer t2's LEFT end when t1's left goto was OW/undefined; 2/8 the
		# mirror.
		for j in 4:
			var dir := 1 << j
			var okey := "%s%s_Exit" % [hex_even(owrc1), "%02X" % dir]
			if dir == 1 or dir == 4:
				if n2c != "" and (n1d == "" or _goto_is_ow(n1d)):
					set_sd(okey, n2c)
					continue
				if n2a != "" and (n1b == "" or _goto_is_ow(n1b)):
					set_sd(okey, n2a)
			elif n2a != "" and (n1b == "" or _goto_is_ow(n1b)):
				set_sd(okey, n2a)
			elif n2c != "" and (n1d == "" or _goto_is_ow(n1d)):
				set_sd(okey, n2c)
		# ---- (5) 2x2 end grid (:491-518), pairs (1d,2c) then (1b,2a): t2's
		# ends inherit t1's end destinations; OW destinations land at t1's
		# cell via the `_OWRC` row (GM writes its `_OvrwA_<owrc1>` static
		# string as the goto — the port's "_OvrwA_" + hex form, same routing)
		for pair in [[n1d, n2c], [n1b, n2a]]:
			var g1 := str(pair[0])
			var g2 := str(pair[1])
			if g2 == "":
				continue
			if g1 != "":
				if not _goto_is_ow(g1):
					set_sd(g1 + "_goto_reen", g2)          # :505
					set_sd(g2 + "_goto_reen", g1)          # :507
				else:
					set_sd(g2 + "_goto_reen", "_OvrwA_" + hex_even(owrc1))
			if g1 == "" or _goto_is_ow(g1):
				set_sd(g2 + "_OWRC", owrc1)                # :513
		# ---- (6) per-room rows (:519-531): t2's non-landlocked rooms carry
		# t1's cell + slot town (`_Overworld_Town_Name` feeds GM's
		# `_Warp_Qualified` flute lane — unported port-side, rows kept)
		for rm in spawn_db.get("towns", {}):
			if str(spawn_db.towns[rm]) != t2 or landlocked.has(str(rm)):
				continue
			set_sd(str(rm) + "_OWRC", owrc1)
			set_sd(str(rm) + "_Overworld_Town_Name", t1)


## R5 S6 (S2 box): the OW biome census, Overworld_Create:274-288 verbatim
## via Overworld_init_data_biome (args BIOME, members, IS_RANDO, then
## Special/Primary/Secondary/Tertiary; -1 = no row). TSRC values are
## (page | byte) with page = the static OW sheet's dl_tileset index 4 << 8
## (`_TS1`, Overworld_Create:16-20 — the port's ow_tsrc.json tset 4).
## _PATH_ registers with IS_RANDO 0 -> never in the shuffle.
const OW_TS1 := 4 << 8
const OW_BIOMES: Array[Dictionary] = [
	{"name": "_FIELD", "rando": 1, "sp": 35, "p": 32, "s": -1, "t": -1},
	{"name": "_DESER", "rando": 1, "sp": 37, "p": 36, "s": 38, "t": -1},
	{"name": "_BEACH", "rando": 1, "sp": 67, "p": 65, "s": 64, "t": -1},
	{"name": "_FORES", "rando": 1, "sp": -1, "p": 48, "s": -1, "t": -1},
	{"name": "_SWAMP", "rando": 1, "sp": 57, "p": 56, "s": -1, "t": -1},
	{"name": "_CEMET", "rando": 1, "sp": 45, "p": 44, "s": 46, "t": 47},
	{"name": "_VOLCA", "rando": 1, "sp": -1, "p": 40, "s": -1, "t": -1},
	{"name": "_PATH_", "rando": 0, "sp": -1, "p": -1, "s": -1, "t": -1},
]


## The scene-rando census (scripts/extract_scene_rando.py -> the offline
## twin of data_scene_rando.gml).  "groups" is in GM `_Group_ID_Index<i>`
## order (== the data_scene_rando registration first-appearance order the
## extractor replays), so the shuffle stream matches GM verbatim.
static var _scene_db_cache := {}
static func scene_db() -> Dictionary:
	if _scene_db_cache.is_empty():
		var f := ModFiles.open("res://data/scene_rando.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				# JSON gives floats, and `45 in [45.0]` is false in GDScript
				for k in ["class_b", "class_d"]:
					d[k] = Array(PackedInt32Array(d.get(k, [])))
				_scene_db_cache = d
	return _scene_db_cache


## R5 S1 (Rando_randomize_scenes.gml, 31 lines): per authored scene group
## with >1 members, shuffle the list against a copy and write
## `_SceneRando_Scene_Randomized<s1> = s2` (self-rows kept, GM :19-24).
## GM :9-10 latch global.SceneRando_enabled + save_game_pref
## (RandoData.latch_generated), then reseed — ONE stream for the whole loop.
func randomize_scenes() -> void:
	_srand(seed_val)                                       # :3
	var groups: Array = scene_db().get("groups", [])       # :7 by _Group_ID_Index
	for grp in groups:
		var lst: Array = grp.get("scenes", [])
		if lst.size() <= 1:                                # :15 shuffle only >1
			continue
		var copy: Array = lst.duplicate()                  # :17
		_shuffle(copy)                                      # :18
		for j in lst.size():                               # :19-24 self-rows kept
			set_sd("_SceneRando_Scene_Randomized" + str(lst[j]), copy[j])


## R5 S6 (Rando_randomize_overworld_biomes.gml, 60 lines): shuffle the
## opt-in biomes and remap each one's TIER tsrcs to its replacement's
## same tier (?? the replacement's Primary). Row = the json map
## hex_str(a_tsrc) -> int b_tsrc. GM-exact quirks kept: only tier rows
## remap (member VARIANT tiles stay original-biome); the consumer masks
## the low 2 bits at apply time; walkability never remaps.
func randomize_overworld_biomes() -> void:
	_srand(seed_val)                                       # :3
	var la: Array = []
	for b in OW_BIOMES:                                    # :10-18 (Biome_dm
		if int(b.rando):                                   #  order + opt-in)
			la.append(b)
	var lb: Array = la.duplicate()
	_shuffle(lb)                                           # :20
	var map := {}
	for i in range(la.size() - 1, -1, -1):                 # :21-52 descending
		var a: Dictionary = la[i]
		var b: Dictionary = lb[i]
		if int(b.p) < 0:                                   # :26-27 b needs a
			continue                                       #  Primary (all do)
		var bp := OW_TS1 | int(b.p)
		if str(a.name) != str(b.name):
			print("RANDO biome %s -> %s art" % [a.name, b.name])
		for tier in ["p", "s", "t", "sp"]:                 # :28-50 P/S/T/Special
			if int(a[tier]) < 0:
				continue
			var v := (OW_TS1 | int(b[tier])) if int(b[tier]) >= 0 else bp
			map[hex_even(OW_TS1 | int(a[tier]))] = v
	set_sd("_Overworld_TSRC_Randomized", JSON.stringify(map))  # :54-55


# --------------------------------------------------------------- the spine
## Rando_generate.gml (core-items slice)
func generate(quest: int, seed_: int, spawn_db: Dictionary) -> void:
	quest_num = quest
	seed_val = seed_ & 0xFFFFFFFF
	spells_list = ["_PROTECT", "_JUMP", "_HEAL", "_FAIRY", "_FIRE",
		"_REFLECT", "_ENIGMA", "_THUNDER"]
	towns_list = ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru",
		"_Darunia", "_New_Kasuto", "_Old_Kasuto"]
	if quest_num == 2:                     # :45-61
		spells_list.append("_SUMMON")
		towns_list.append("_Bulblin")
	# vanilla spell<->town rows, UNCONDITIONAL (:65-82)
	var vanilla := {"_PROTECT": "_Rauru", "_JUMP": "_Ruto", "_HEAL": "_Saria",
		"_FAIRY": "_Mido", "_FIRE": "_Nabooru", "_REFLECT": "_Darunia",
		"_ENIGMA": "_New_Kasuto", "_THUNDER": "_Old_Kasuto",
		"_SUMMON": "_Bulblin"}
	for sp in vanilla:
		set_sd(str(sp) + "_Location", vanilla[sp])
		set_sd(str(vanilla[sp]) + "_Spell", sp)
	set_sd("_Rando_Seed", seed_val)        # :97
	# seed-name preview (:113-140, spoiler flavor)
	var nm := ["_CANDLE", "_GLOVE", "_RAFT", "_BOOTS", "_FLUTE", "_CROSS",
		"_HAMMER", "_BRACELET", "_MIRROR", "_FLOWER", "_BOOK", "_MEAT",
		"_SHIELD", "_ALLKEY", "_PENDANT", "_SWORD"]
	var s := "Rando_SEED Quest-%d $%08X.  " % [quest_num, seed_val]
	for i in range(7, -1, -1):
		s += nm[(seed_val >> (i << 2)) & 15] + ", "
	sdm("==========================================================")
	sdm("------------------  QUEST-%d  ------------------" % quest_num)
	sdm(s)
	if spell_locations_on or item_locations_on:        # :237-277
		reroll_puzzles()
		build_locations(spawn_db)
	# :278-281: these four are made for every file, the RANDO OPTIONS page can turn them on
	randomize_overworld_biomes()
	randomize_scenes()
	randomize_dungeon_tilesets()
	randomize_palettes(spawn_db)
	randomize_enemies(spawn_db)                        # :282 (gates internal)
	# level costs (:283-328): stat columns width-1 DOWN to 0. Rounding =
	# GM banker's (_gm_round; the R3 slice used roundi — envelope fixed R4)
	if level_costs_on:
		_srand(seed_val)
		for i in range(Player.DG_XP_NEXT.size() - 1, -1, -1):
			var prev := -1
			var floor_v := 1
			for j in Player.DG_XP_NEXT[i].size():
				var cur := int(Player.DG_XP_NEXT[i][j])
				if prev == -1:
					floor_v = cur
				if prev == -1 or cur != prev:
					prev = cur
					var hi := cur + _gm_round(cur * 0.25)
					var lo := cur - _gm_round(cur * 0.25)
					var v := lo + _irandom(hi - lo)
					lo = floor_v + 1
					hi = 9999 - (Player.DG_XP_NEXT[i].size() - 1 - j)
					floor_v = clampi(v, lo, hi)
				set_sd("_Level_Cost" + hex2(i) + hex2(j), floor_v)
	# XP (:329-355): every dl_XP index written (zeros stay 0 — the apply's
	# no-fallback twin of the HP lane)
	if xp_on:
		_srand(seed_val)
		for i in StatTables.DL_XP_DEFAULT.size():
			var xv := int(StatTables.DL_XP_DEFAULT[i])
			if xv:
				var x0 := maxi(_gm_round(xv * 0.25), 1)
				xv = maxi((xv - x0) + _irandom(x0 * 2), 1)
			set_sd("_XP" + hex2(i), xv)
	if town_locations_on:                              # :356-359 (R5 S5)
		randomize_town_locations(spawn_db)
	if dungeon_locations_on:                           # :363 (R5 S4a)
		randomize_dungeon_locations(spawn_db)
	if dungeon_boss_on:                                # :569 (R5 S4b; chains
		randomize_dungeon_boss(spawn_db)               # on S4a's A rows)
	if spell_costs_on:                                 # :842
		randomize_spell_costs()
	if spell_locations_on:
		randomize_spell_locations()
	# _<SPELL>_Location_Num rows (:962-970)
	for sp in spells_list:
		var tn := str(sd(str(sp) + "_Location", "0"))
		set_sd(str(sp) + "_Location_Num",
			int(gml_val(locations.get(tn + "_Spell_Location_Num"), -1)))
	if item_locations_on:                              # :971-991
		# (GM latches the RandoHints_enabled PREF at :973 — the port derives
		# it per file from the loaded settings instead; recorded dialect)
		prepare_hints()                                # :975-978 (VER 2)
		randomize_items(spawn_db)
		generate_hints()                               # :981

# ----------------------------------------------------------- sidecar output
static func spoiler_path(slot: int) -> String:
	return "%ssave_%d_Rando_Spoiler.txt" % [SaveGame.dir, slot]


## Rando_randomize_file.gml:63-99 — merge-write the three sidecars. A
## non-empty `settings` snapshot maps onto the generator fields (the R6
## register lane + debug lanes); empty keeps the R3 field defaults.
## `latch`: the RANDO OPTIONS states follow the settings and go to the preferences; the debug
## lane --rando-gen leaves both alone. False: not all of it could be written.
static func generate_for_slot(slot: int, seed_: int, quests_: Array = [1],
		settings := {}, latch := true) -> bool:
	var w := build_world(slot, seed_, quests_, settings)
	if not write_world(slot, w):
		return false
	if latch:
		RandoData.latch_generated(settings)
		OptionsMenu.save_prefs()
	print("RANDO generated: slot %d seed $%08X quests %s (%d spoiler lines)"
		% [slot, seed_, str(quests_), w.spoiler.size()])
	return true


## The contents of the three files, `full` with the quests the slot has already.
static func build_world(slot: int, seed_: int, quests_: Array, settings: Dictionary) -> Dictionary:
	var spawn_db = SceneLoader.load_json("res://data/spawns.json")
	var full := SaveGame.read_json(RandoData.sidecar_path(slot))   # existing quests MERGE (:65-77)
	var spoiler_all: Array[String] = []
	var tileset_last := {}
	for q in quests_:
		var g := RandoGen.new()
		if not settings.is_empty():
			g.apply_settings(settings)
		# quest-2 seed = q1 ^ $FFFFFFFF (FileSelect_change_rando_seed:6-11)
		var qseed := seed_ if int(q) == 1 else (seed_ ^ 0xFFFFFFFF)
		g.generate(int(q), qseed, spawn_db)
		full["_Quest%s_Rando_Data" % hex2(int(q))] = JSON.stringify(g.sd_map)
		spoiler_all.append_array(g.spoiler)
		tileset_last = g.tileset_map
	return {"full": full, "tileset": tileset_last, "spoiler": spoiler_all}


static func write_world(slot: int, w: Dictionary) -> bool:
	# The dungeon-tileset sidecar is NOT quest-merged: GM rewrites the whole
	# file per generation run (Rando_randomize_file:84-87) — last quest wins.
	# The world itself comes last: where it is, the other two are (RandoData.load_for_slot).
	return SaveGame.write_text(RandoData.tileset_path(slot), JSON.stringify(w.tileset), true) \
		and SaveGame.write_text(spoiler_path(slot), "\n".join(w.spoiler) + "\n", true, true) \
		and SaveGame.write_text(RandoData.sidecar_path(slot), JSON.stringify(w.full))
