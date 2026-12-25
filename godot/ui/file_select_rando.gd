class_name FileSelectRando
extends RefCounted
## The RANDO SETTINGS pages of the file select (State_RANDO): FileSelect_Create_Rando.gml
## (rows and texts), FileSelect_RandoState*_update.gml and FileSelect_RandoOTHER_*_update.gml
## (input), FileSelect_Draw_Rando.gml and FileSelect_Draw_RandoState_OTHER.gml (drawing).
## `s` holds the settings under the keys of the save file's `_Save_File_Settings`
## (FileSelect_Rando_get_rando_settings.gml); REGISTER stores them in the slot.
## The rows SHUFFLE SCENES and SHUFFLE OVERWORLD GRAPHICS are the port's own (task #224).
## They come last before BACK, so every row of GM keeps its place and only BACK is 12 px lower.

enum { ST_MAIN, ST_ITEM, ST_SPELL, ST_DUNGEON, ST_ENEMY, ST_OTHER, ST_SEED }
enum { OTH_MAIN, OTH_ITEMS, OTH_SPELLS, OTH_SKILLS, OTH_REQUIRE }

var state := ST_MAIN
var other_state := OTH_MAIN
var cursors := {ST_MAIN: 0, ST_ITEM: 0, ST_SPELL: 0, ST_DUNGEON: 0, ST_ENEMY: 0,
	ST_OTHER: 0, ST_SEED: 0}
var oth_cursors := {OTH_ITEMS: 0, OTH_SPELLS: 0, OTH_SKILLS: 0, OTH_REQUIRE: 0}
var item_cursor := 0            # RandoOTHER_ITEMS_item_cursor
var seed_edit := false          # RandoSEED_EDIT_state
var seed_char := 0              # RandoSeedChar_cursor
var file_num := 1               # Register_file_num
var seeds := {}                 # "<file>_<quest>" -> 32-bit seed (dm_RandoSeeds)
var s := DEFAULTS.duplicate()
## ItemLocations_DARKROOM_DIFFICULTY: the row steps this, and init_settings leaves it as it is
var _dark_room := 0

## FileSelect_init_rando_settings.gml. The three keys at the end are the port's own, two
## rows here and DIFFICULTY on the REGISTER page; `_Kakusu_Count` is 12.
const DEFAULTS := {
	"_LimitObscure": 0, "_DarkRoom_Difficulty": 0,
	"_Item_Location_Hint": 0, "_Zelda_Hint": 0,
	"_Randomize_Item_Locations": 0, "_Randomize_PBAG_Locations": 0,
	"_Randomize_Key_Locations": 0, "_Randomize_Skill_Locations": 0,
	"_Randomize_Spell_Locations": 0, "_Randomize_Spell_Cost": 0,
	"_Randomize_Dungeon_Room": 0, "_Randomize_Dungeon_Locations": 0,
	"_Randomize_Dungeon_Boss": 0, "_Randomize_Town_Locations": 0,
	"_Randomize_Enemy_Difficulty": 1, "_Randomize_Enemy_Method": 0,
	"_Randomize_Enemy_Spawner": 0, "_Randomize_Enemy_ENIGMA": 0,
	"_Randomize_Enemy_HP": 0, "_Randomize_Enemy_Damage": 0,
	"_Randomize_Level_Cost": 0, "_Randomize_XP": 0,
	"_Randomize_Palette": 0, "_Randomize_Dungeon_Tileset_": 0,
	"_File_Start_Quest": 1, "_File_Start_Level_Attack": 1,
	"_File_Start_Level_Magic": 1, "_File_Start_Level_Life": 1,
	"_File_Start_CANDLE": 0, "_File_Start_FLUTE": 0, "_File_Start_MEAT": 0,
	"_File_Start_SHIELD": 0, "_File_Start_RING": 0, "_File_Start_PENDANT": 0,
	"_File_Start_SWORD": 0, "_File_Start_FEATHER": 0, "_File_Start_NOTE": 0,
	"_File_Start_MAP1": 0, "_File_Start_MAP2": 0,
	"_File_Start_Dolls": 0, "_File_Start_Container_HP": CONT_MIN,
	"_File_Start_Container_MP": CONT_MIN,
	"_File_Start_PROTECT": 0, "_File_Start_JUMP": 0, "_File_Start_HEAL": 0,
	"_File_Start_FAIRY": 0, "_File_Start_FIRE": 0, "_File_Start_REFLECT": 0,
	"_File_Start_ENIGMA": 0, "_File_Start_THUNDER": 0,
	"_File_Start_STABDOWN": 0, "_File_Start_STABUP": 0,
	"_Kakusu_Required_Count": KAKUSU_COUNT, "_Crystal_Required_Count": CRYSTAL_COUNT,
	"_ForceQuitPenalty": 1,
	"_Randomize_Scene": 0, "_Randomize_Overworld_Biome": 0,
	HardMode.SETTING: 0,
}
const CONT_MIN := 3             # f.CONT_MIN_HP / _MP
const CONT_MAX := 9
const KAKUSU_COUNT := 12
const CRYSTAL_COUNT := 6
const LEVEL_MAX := 9            # STAT_LEVEL_MAX
const DIFFICULTY_MAX := 4       # g.RandoEnemy_difficulty_MAX

# Rows are [label, kind, setting or page, description...]. The texts are GM's, letter for
# letter; "{" ends a line.
const _HANDICAP := "NOTE: THIS IS A HANDICAP AND DOES NOT AFFECT THE RANDOMIZATION LOGIC"
const MAIN_ROWS := [
	["ITEMS", "sub", ST_ITEM,
		"ITEM RANDO SETTINGS{{NOTE: WITH THE FLUTE ITEM, YOU CAN WARP TO VISITED TOWNS.{{"
			+ "HOLD THE CAST MAGIC BUTTON, THEN PRESS THE FLUTE BUTTON TO SEQUENCE THROUGH TOWNS."],
	["SPELLS", "sub", ST_SPELL,
		"SPELL RANDO SETTINGS"],
	["ENEMIES", "sub", ST_ENEMY,
		"ENEMY RANDO SETTINGS"],
	["DUNGEONS AND TOWNS", "sub", ST_DUNGEON,
		"DUNGEON AND TOWN RANDO SETTINGS"],
	["LEVEL COSTS", "tog", "_Randomize_Level_Cost",
		"LEVEL COST VARIATION:{-25% TO +25%"],
	["XP", "tog", "_Randomize_XP",
		"ENEMY XP AND PBAG XP VARIATION:{-25% TO +25%"],
	["OTHER", "sub", ST_OTHER,
		"-GAME OVER WARPING PENALTY{{-RANDOMIZE COLORS{{-START QUEST{{-START LEVELS{{-START "
			+ "ITEMS{{-START SPELLS{{-VARIOUS REQUIREMENTS"],
	["SEED", "sub", ST_SEED,
		"EDIT RANDOMIZATION SEED"],
	["DONE", "back", ""],
]
const ITEM_ROWS := [
	["GENERAL ITEMS", "tog", "_Randomize_Item_Locations",
		"ITEMS INCLUDED IN THE MIX:{-MAIN ITEMS{-QUEST ITEMS{-TREASURE MAPS{-CONTAINER "
			+ "PIECES{-1UP DOLLS{"],
	["PBAGS", "tog", "_Randomize_PBAG_Locations",
		"INCLUDE PBAGS IN THE MIX"],
	["KEY-SANITY", "tog", "_Randomize_Key_Locations",
		"INCLUDE KEYS IN THE MIX",
		"TO VIEW KEY INFO: OPEN THE SPELL MENU AND HOLD XBOX-Y BUTTON.{{NOTE: THIS WILL "
			+ "FORCE THE ALLKEY TO ITS VANILLA LOCATION."],
	["LIMIT OBSCURE LOCATIONS", "tog", "_LimitObscure",
		"SOME ITEM LOCATIONS ARE OBSCURE, MAKING THE TIME IT TAKES TO GET TO ONE FAIRLY "
			+ "LENGTHY. THIS SETTING LIMITS THE CHANCE A PROGRESSION ITEM WILL BE AT ONE."],
	["DARK ROOM DIFFICULTY", "dark", "_DarkRoom_Difficulty",
		"0(VANILLA): PROGRESSION ITEMS CAN BE LOCKED BEHIND DARK ROOMS AT A HANDFULL OF "
			+ "LOCATIONS:{-THE CAVE S OF NORTH CASTLE{-SEVERAL LOCATIONS BEYOND CAVE BETWEEN RAURU "
			+ "WOODS AND PARAPA DESERT{{1: PROGRESSION ITEMS CAN BE LOCKED BEHIND DARK ROOMS OF "
			+ "MODERATE DIFFICULTY",
		"2: PROGRESSION ITEMS CAN BE LOCKED BEHIND ANY DARK ROOM"],
	["ITEM HINTS", "tog", "_Item_Location_Hint",
		"NPCS AND DIALOGUE OBJECTS WITH A '?' ABOVE THEM WILL GIVE A HINT TO THE LOCATION OF "
			+ "AN ITEM",
		"TO VIEW FOUND HINTS: OPEN THE SPELL MENU AND HOLD XBOX-B BUTTON."],
	["ZELDA HINT", "zelda", "_Zelda_Hint",
		"FLUTE: ZELDA GIVES A HINT TO THE LOCATION OF THE FLUTE.{NOTE THAT IF YOU START WITH "
			+ "THE FLUTE, THIS HINT WILL BE USELESS.",
		"ALLKEY: ZELDA GIVES A HINT TO THE LOCATION OF THE ALLKEY.{THIS OPTION IS NOT "
			+ "AVAILABLE WITH KEY-SANITY TURNED ON.{{JUMP TOWN: ZELDA GIVES A HINT TO WHICH TOWN "
			+ "THE JUMP SPELL IS IN{{TO VIEW FOUND HINTS: OPEN THE SPELL MENU AND HOLD XBOX-B "
			+ "BUTTON."],
	["BACK", "back", ""],
]
const SPELL_ROWS := [
	["TOWN SPELL", "tog", "_Randomize_Spell_Locations",
		"SHUFFLE WHICH SPELL A WISE MAN WILL GIVE YOU"],
	["SPELL COSTS", "tog", "_Randomize_Spell_Cost",
		"COST VARIATION:{-25% TO +10%"],
	["BACK", "back", ""],
]
const DUNGEON_ROWS := [
	["SHUFFLE DUNGEON LOCATIONS", "tog", "_Randomize_Dungeon_Locations",
		"- ASSIGNS EACH OVERWORLD DUNGEON TILE A DUNGEON FROM A SHUFFLED LIST",
		"- REQUIRES ITEM RANDO ENABLED{{- INCLUDES THE 7 1ST QUEST DUNGEONS IN THE SHUFFLE"],
	["SHUFFLE DUNGEON BOSSES", "tog", "_Randomize_Dungeon_Boss",
		"- ASSIGNS EACH ONE OF THE 6 CRYSTAL DUNGEONS A BOSS FROM A SHUFFLED LIST",
		"- INCLUDES THE 6 CRYSTAL DUNGEON BOSSES IN THE SHUFFLE"],
	["SHUFFLE TOWN LOCATIONS", "tog", "_Randomize_Town_Locations",
		"- ASSIGNS EACH OVERWORLD TOWN TILE A TOWN FROM A SHUFFLED LIST",
		"- INCLUDES THE 8 1ST QUEST TOWNS IN THE SHUFFLE"],
	# the port's own row (task #224): GM has no option for _Randomize_Scene
	["SHUFFLE SCENES", "tog", "_Randomize_Scene",
		"- SWAPS EACH DUNGEON AND TOWN ROOM WITH ONE FROM ITS SHUFFLE GROUP"],
	["BACK", "back", ""],
]
const ENEMY_ROWS := [
	["DIFFICULTY", "diff", "_Randomize_Enemy_Difficulty",
		"DIFFICULTY RANK OF ENEMIES THAT GET RANDOMIZED"],
	["ENEMY RANDO METHOD", "meth", "_Randomize_Enemy_Method",
		"SPAWNS: SHUFFLE ENEMY SPAWN LOCATIONS",
		"TYPES:  SHUFFLE ENEMY TYPES{{NOTE: 'SPAWNS' IS THE NORMAL WAY TO GO. 'TYPES' COULD "
			+ "POTENTIALLY TURN A COMMON ENEMY INTO A MUCH MORE DIFFICULT ONE MEANING THAT YOU'D "
			+ "END UP WITH A LOT OF THE MORE DIFFICULT ENEMY."],
	["ENEMY SPAWNERS", "tog", "_Randomize_Enemy_Spawner",
		"SHUFFLE THE SPAWN LOCATIONS ENEMY SPAWNERS.",
		"NOTE: DROP SPAWNERS KEEP THEIR VANILLA LOCATIONS BUT THE ENEMY THAT SPAWNS FROM "
			+ "EACH DROP IS RANDOMIZED."],
	["ENIGMA SPELL EFFECT", "tog", "_Randomize_Enemy_ENIGMA",
		"ENEMIES TRANSFORM INTO A RANDOM ENEMY INSTEAD OF A BASIC BLUE SLIME"],
	["ENEMY HP", "tog", "_Randomize_Enemy_HP",
		"HP VARIAION:{-25% TO +25%"],
	["ENEMY DAMAGE", "tog", "_Randomize_Enemy_Damage",
		"DAMAGE VARIAION:{-25% TO +25%"],
	["BACK", "back", ""],
]
const OTHER_MAIN_ROWS := [
	["GAME OVER WARPING PENALTY", "tog", "_ForceQuitPenalty",
		"ON(VANILLA): XP LOSS OF 75%{{OFF(RECOMMENDED): NO PENALTY",
		"GAME OVER WARPING IS WHEN A GAME OVER IS FORCED BY HOLDING LT+RT+SELECT.{{"
			+ "BACKTRACKING IS MUCH MORE LIKELY IN RANDO SO THE ABILITY TO FREELY WARP BACK TO THE "
			+ "TOWN YOU SAVED AT CAN SAVE A LOT OF TIME.{{NOTE: A GAME OVER VIA LOSING ALL LIVES "
			+ "WILL STILL INCUR THE VANILLA 75% PENALTY.{"],
	["RANDOMIZE COLORS", "tog", "_Randomize_Palette",
		"THIS CAN BE ADJUSTED IN THE OPTIONS MENU ONCE IN GAME."],
	["SHUFFLE DUNGEON GRAPHICS", "tog", "_Randomize_Dungeon_Tileset_",
		"- ASSIGNS EACH DUNGEON GRAPHICS FROM A SHUFFLED LIST",
		"- INCLUDES ALL ORIGINAL, AND CUSTOM DUNGEON GRAPHICS IN THE SHUFFLE"],
	["START QUEST", "quest", "_File_Start_Quest",
		"WHICH QUEST TO START ON"],
	["START ATTACK LEVEL", "level", "_File_Start_Level_Attack",
		"WHAT ATTACK LEVEL TO START AT",
		_HANDICAP],
	["START MAGIC LEVEL", "level", "_File_Start_Level_Magic",
		"WHAT MAGIC LEVEL TO START AT",
		_HANDICAP],
	["START LIFE LEVEL", "level", "_File_Start_Level_Life",
		"WHAT LIFE LEVEL TO START AT",
		_HANDICAP],
	["START ITEMS", "sub", OTH_ITEMS,
		"WHICH ITEMS TO START WITH",
		_HANDICAP],
	["START SPELLS", "sub", OTH_SPELLS,
		"WHICH SPELLS TO START WITH",
		_HANDICAP],
	["START SKILLS", "sub", OTH_SKILLS,
		"WHICH SKILLS TO START WITH",
		_HANDICAP],
	["ADJUST REQUIREMENTS", "sub", OTH_REQUIRE,
		"ADJUST CERTAIN REQUIREMENTS",
		_HANDICAP],
	# the port's own row (task #224): GM has no option for _Randomize_Overworld_Biome
	["SHUFFLE OVERWORLD GRAPHICS", "tog", "_Randomize_Overworld_Biome",
		"- ASSIGNS EACH OVERWORLD BIOME GRAPHICS FROM A SHUFFLED LIST"],
	["BACK", "back", ""],
]
const SEED_ROWS := [
	["EDIT SEED", "seed_edit", "",
		"EDIT THE RANDOMIZATION SEED"],
	["NEW SEED", "seed_new", "",
		"GENERATE A NEW RANDOMIZATION SEED"],
	["BACK", "back", ""],
]
## START ITEMS (dg_RandoOTHER_ITEMS): [setting, sprite, x of its middle, description...]
const START_ITEMS := [
	["_File_Start_CANDLE", "spr_Item_Candle", 164,
		"CANDLE",
		"-LIGHTS UP TORCHES AND DARK ROOMS."],
	["_File_Start_FLUTE", "spr_Item_Flute", 180,
		"FLUTE",
		"-REMOVES OVERWORLD RIVER MONSTERS.{PRESS ATTACK BUTTON TO USE.{{-CAN WARP TO "
			+ "VISITED TOWNS.{HOLD CAST MAGIC BUTTON AND PRESS ATTACK BUTTON TO SEQUENCE THROUGH "
			+ "TOWNS.{{NOTE: IF YOU CHOSE FLUTE AS ZELDA'S HINT, THE HINT WILL BE USELESS."],
	["_File_Start_MEAT", "spr_Item_Meat_1a", 196,
		"BAIT",
		"-DISTRACTS OVERWORLD ENEMIES."],
	["_File_Start_SHIELD", "spr_Item_Shield_2a_2", 212,
		"SHIELD",
		"-BLOCKS ALL PROJECTILES."],
	["_File_Start_RING", "spr_Item_Ring", 228,
		"RING",
		"-REDUCES DAMAGE TAKEN."],
	["_File_Start_PENDANT", "spr_Item_Necklace", 244,
		"PENDANT",
		"-SLOWLY REGENERATES MAGIC."],
	["_File_Start_SWORD", "spr_Item_Sword_1a_3", 260,
		"SWORD",
		"-IS +3 PIXELS LONGER.{{-CAN DAMAGE ENEMIES WITH HARD SKIN.{{-SWORD BEAMS GO "
			+ "FURTHER.{{-WON'T LOSE SWORD BEAMS UNTIL 1 CONTAINER OF HP IS LOST."],
	["_File_Start_FEATHER", "spr_Item_Feather_1a", 276,
		"FEATHER",
		"-THIS IS DOUBLE JUMP AND IS ONLY HERE FOR FUN.{{NOTE: YOU WILL NEED TO ENABLE IT IN "
			+ "THE OPTIONS MENU ONCE IN GAME."],
	["_File_Start_NOTE", "spr_Item_Map", 292,
		"NOTE",
		"-BUILDS A BRIDGE ACROSS SARIA RIVER AFTER TALKING TO RIVER MAN."],
	["_File_Start_MAP1", "spr_Item_Map_2a", 308,
		"WEST TREASURE MAP",
		"-DISPLAYS THE LOCATIONS OF CONTAINERS, 1UPS, GOLD SLIMES, KEYS.{{ONLY FOR ITEMS "
			+ "WITH VANILLA LOCATIONS IN THE WEST HALF OF THE WORLD.{{NOTE: DISPLAYING KEYS ONLY "
			+ "WORKS IN KEY-SANITY AND CAN BE TOGGLED IN THE OPTIONS MENU."],
	["_File_Start_MAP2", "spr_Item_Map_2b", 320,
		"EAST TREASURE MAP",
		"-DISPLAYS THE LOCATIONS OF CONTAINERS, 1UPS, GOLD SLIMES, KEYS.{{ONLY FOR ITEMS "
			+ "WITH VANILLA LOCATIONS IN THE EAST HALF OF THE WORLD.{{NOTE: DISPLAYING KEYS ONLY "
			+ "WORKS IN KEY-SANITY AND CAN BE TOGGLED IN THE OPTIONS MENU."],
	["_File_Start_Dolls", "spr_Item_LifeDoll_1b", 340,
		"NUMBER OF LIFE DOLLS TO START WITH"],
	["_File_Start_Container_HP", "spr_Item_Heart_container_1d", 360,
		"NUMBER OF HEART CONTAINERS TO START WITH"],
	["_File_Start_Container_MP", "spr_Item_Magic_container_1d", 380,
		"NUMBER OF MAGIC CONTAINERS TO START WITH"],
]
const SPELL_KEYS := ["_File_Start_PROTECT", "_File_Start_JUMP", "_File_Start_HEAL",
	"_File_Start_FAIRY", "_File_Start_FIRE", "_File_Start_REFLECT", "_File_Start_ENIGMA",
	"_File_Start_THUNDER"]
const SKILL_KEYS := ["_File_Start_STABDOWN", "_File_Start_STABUP"]
const ITEM_DOLLS := 11          # RandoOTHER_ITEMS_item_cursor_DOLLS / _HEART / _MAGIC
const ITEM_HEART := 12
const ITEM_MAGIC := 13

# --- layout (Create_Rando:13-46, FileSelect_Draw_Rando.gml) ---
const MAIN_X := 146             # dg_RandoMAIN_Options x
const PAGE_X := 160             # RandoOptions_X
const PAGE_Y := 112             # RandoOptions_Y
const VALUE_XR := 334           # viewXC + (viewXC - MAIN_X)
const BACK_PAD := 4             # BACK_PAD1
const TITLE_Y := 16             # Area1_YT - 6 + RANDO_YOFF1
const DESC_XL := 2
const DESC_XR := 126


func rows_for_state() -> Array:
	match state:
		ST_ITEM: return ITEM_ROWS
		ST_SPELL: return SPELL_ROWS
		ST_DUNGEON: return DUNGEON_ROWS
		ST_ENEMY: return ENEMY_ROWS
		ST_OTHER: return OTHER_MAIN_ROWS
		ST_SEED: return SEED_ROWS
	return MAIN_ROWS


## Rows the cursor of the page on screen goes through.
func row_count() -> int:
	if state == ST_OTHER:
		match other_state:
			OTH_ITEMS: return 2                      # the strip, BACK
			OTH_SPELLS: return SPELL_KEYS.size() + 1
			OTH_SKILLS: return SKILL_KEYS.size() + 1
			OTH_REQUIRE: return 3
	return rows_for_state().size()


func cursor() -> int:
	if state == ST_OTHER and other_state != OTH_MAIN:
		return oth_cursors[other_state]
	return cursors[state]


func _set_cursor(v: int) -> void:
	if state == ST_OTHER and other_state != OTH_MAIN:
		oth_cursors[other_state] = v
	else:
		cursors[state] = v


func _on(key: String) -> bool:
	return int(s[key]) != 0


func init_settings() -> void:
	s = DEFAULTS.duplicate()


func seed_key(file: int, quest: int) -> String:
	return "%d_%d" % [file, quest]


## FileSelect_change_rando_seed CASE 1: q2 = q1 ^ $FFFFFFFF.
func change_seed(file: int, seed_v: int) -> void:
	seeds[seed_key(file, 1)] = seed_v & 0xFFFFFFFF
	seeds[seed_key(file, 2)] = (seed_v ^ 0xFFFFFFFF) & 0xFFFFFFFF


func file_seed(file: int, quest: int) -> int:
	return int(seeds.get(seed_key(file, quest), 0))


## Rando_get_new_seed.gml: the seed randomize() picks. The port takes one beside the
## engine's stream, which starting a file seeds again anyway (FileSelect_Step.gml:160).
static func new_seed() -> int:
	return randi() & 0xFFFFFFFF


## FileSelect_register_file.gml:12, the 18 settings that make a file a rando file. The
## port's own two rows are not among them.
func rando_on() -> bool:
	for k in ["_Randomize_Palette", "_Randomize_Dungeon_Tileset_",
			"_Randomize_Item_Locations", "_Randomize_PBAG_Locations",
			"_Randomize_Skill_Locations", "_Randomize_Spell_Locations",
			"_Randomize_Spell_Cost", "_Randomize_Enemy_Method",
			"_Randomize_Enemy_Spawner", "_Randomize_Enemy_ENIGMA",
			"_Randomize_Enemy_HP", "_Randomize_Enemy_Damage",
			"_Randomize_Dungeon_Room", "_Randomize_Dungeon_Locations",
			"_Randomize_Dungeon_Boss", "_Randomize_Town_Locations",
			"_Randomize_Level_Cost", "_Randomize_XP"]:
		if _on(k):
			return true
	return false


## FileSelect_Rando_is_on.gml: what the MAIN page (`option`, a row of MAIN_ROWS) and the
## REGISTER page (-1) show as ON. It counts less than rando_on: PBAG LOCATIONS does nothing
## and the dungeons' places are not shuffled while GENERAL ITEMS is off. SHUFFLE SCENES
## lights its own row, but does not make the file a rando file.
func is_on(option := -1) -> bool:
	var items := _on("_Randomize_Item_Locations")
	var on := [items,
		_on("_Randomize_Spell_Locations") or _on("_Randomize_Spell_Cost"),
		int(s["_Randomize_Enemy_Method"]) != 0 or _on("_Randomize_Enemy_Spawner")
			or _on("_Randomize_Enemy_ENIGMA") or _on("_Randomize_Enemy_HP")
			or _on("_Randomize_Enemy_Damage"),
		(items and _on("_Randomize_Dungeon_Locations")) or _on("_Randomize_Dungeon_Boss")
			or _on("_Randomize_Town_Locations"),
		_on("_Randomize_Level_Cost"), _on("_Randomize_XP"),
		_on("_Randomize_Palette") or _on("_Randomize_Dungeon_Tileset_")]
	if option < 0:
		return on.has(true)
	return on[option] or (option == 3 and _on("_Randomize_Scene"))


## The settings snapshot (FileSelect_Rando_get_rando_settings.gml); `_File_Start_Items`
## is made of the start items' bits (:41-51).
func get_settings() -> Dictionary:
	var out := s.duplicate()
	var bits := 0
	for i in ITEM_DOLLS:
		if _on(START_ITEMS[i][0]):
			bits |= start_item_bit(i)
	out["_File_Start_Items"] = bits
	return out


const START_ITEM_OBJ := ["ItmA0", "ItmA4", "ItmAB", "ItmAE", "ItmAF", "ItmAC", "ItmA7",
	"ItmK7", "ItmC1", "ItmK8", "ItmK9"]

static func start_item_bit(i: int) -> int:
	return _item_bit(START_ITEM_OBJ[i])


static func _item_bit(obj: String) -> int:
	ItemPickup.known("")
	var e: Dictionary = ItemPickup._registry.get(obj, {})
	return int(e.get("bit", 0))


# ------------------------------------------------------------------- input
const SND_CONFIRM := "_ChooseChar"               # CONFIRM_SOUND_THEME1, BACK_SOUND_THEME1
const SND_CURSOR := "_CursorFileSelect"          # CURSOR_SOUND_THEME2
const SND_TYPE_CHR2 := "snd_Z1_TypeCharacter01.wav"

## One frame of the page on screen. False: MAIN was left, back to REGISTER.
func tick(host: FileSelect) -> bool:
	var confirm := GameInput.jump_pressed or GameInput.pause_pressed
	var back := GameInput.other1_pressed or GameInput.key_pressed(KEY_BACKSPACE)
	var select := GameInput.magic_pressed
	var left := (GameInput.pressed & GameInput.L) != 0
	var right := (GameInput.pressed & GameInput.R) != 0
	var up := (GameInput.pressed & GameInput.U) != 0
	var down := (GameInput.pressed & GameInput.D) != 0
	if state == ST_SEED and seed_edit:
		_tick_seed_edit(host, back or GameInput.pause_pressed, select, left, right, up, down)
		return true
	if back or (confirm and cursor() == row_count() - 1):
		host._sfx(SND_CONFIRM)
		if state == ST_MAIN:
			return false
		if state == ST_OTHER and other_state != OTH_MAIN:
			other_state = OTH_MAIN
		else:
			state = ST_MAIN
		return true
	# up and down change the item in the START ITEMS strip, where only Select moves on
	var strip := state == ST_OTHER and other_state == OTH_ITEMS
	if select or ((up or down) and not strip):
		_move_cursor(1 if select or down else -1)
		host._sfx(SND_CURSOR)
		return true
	if state == ST_OTHER and other_state != OTH_MAIN:
		_tick_other(host, confirm, left, right, up, down)
	else:
		_tick_row(host, confirm, left, right)
	return true


## FileSelect_RandoStateITEM_update.gml:13-41: with GENERAL ITEMS off the cursor passes
## over the rows that depend on it.
func _move_cursor(dir: int) -> void:
	var n := row_count()
	var c := cursor()
	for i in n:
		c = (c + dir + n) % n
		if not (state == ST_ITEM and c >= 1 and c <= 6 and not _on("_Randomize_Item_Locations")):
			break
	_set_cursor(c)


func _tick_row(host: FileSelect, confirm: bool, left: bool, right: bool) -> void:
	var row: Array = rows_for_state()[cursor()]
	var kind: String = row[1]
	if kind in ["sub", "seed_edit", "seed_new"]:
		if not confirm:
			return
	elif kind == "back" or not (confirm or left or right):
		return
	var dir := -1 if left else 1
	if state == ST_OTHER:
		dir = 1 if right or confirm else -1
	match kind:
		"sub":
			_open_page(int(row[2]))
		"seed_edit":
			seed_edit = true
			seed_char = 0
		"seed_new":
			cursors[ST_SEED] = 0
			change_seed(file_num, new_seed())
			_combo_e(host)
			return
		"tog":
			_toggle(row[2])
		"zelda":
			# ALLKEY is passed over while KEY-SANITY is on (ITEM_update:80-103)
			var z := int(s["_Zelda_Hint"])
			for i in 4:
				z = (z + 4 + dir) % 4
				if z != 2 or not _on("_Randomize_Key_Locations"):
					break
			s["_Zelda_Hint"] = z
		"dark":
			_dark_room = (_dark_room + 3 + dir) % 3
			s[row[2]] = _dark_room
		"meth":
			s[row[2]] = (int(s[row[2]]) + 3 + dir) % 3
		"diff":
			s[row[2]] = _cycle1(int(s[row[2]]), dir, DIFFICULTY_MAX)
		"quest":
			s[row[2]] = _cycle1(int(s[row[2]]), dir, 2)
		"level":
			s[row[2]] = _cycle1(int(s[row[2]]), dir, LEVEL_MAX)
	host._sfx(SND_CONFIRM)


## 1..n, round and round
static func _cycle1(v: int, dir: int, n: int) -> int:
	return (v - 1 + n + dir) % n + 1


func _open_page(page: int) -> void:
	if state == ST_OTHER:
		other_state = page
		oth_cursors[page] = 0
		if page == OTH_ITEMS:
			item_cursor = 0
		return
	state = page
	cursors[page] = 0
	if page == ST_SEED:
		seed_edit = false
		seed_char = 0


func _toggle(key: String) -> void:
	s[key] = 0 if _on(key) else 1
	# the ALLKEY hint gives way to FLUTE when KEY-SANITY goes on, or the hints under it
	# (ITEM_update:62-78, :122-135)
	if key in ["_Item_Location_Hint", "_Randomize_Key_Locations"] and _on(key) \
			and int(s["_Zelda_Hint"]) == 2 and _on("_Randomize_Key_Locations"):
		s["_Zelda_Hint"] = 1


## FileSelect_RandoOTHER_ITEMS / SPELLS / SKILLS / REQUIRE_update.gml. BACK has nothing
## left to do here.
func _tick_other(host: FileSelect, confirm: bool, left: bool, right: bool, up: bool,
		down: bool) -> void:
	var c := cursor()
	if c == row_count() - 1:
		return
	var h := left or right
	var start := GameInput.pause_pressed
	match other_state:
		OTH_ITEMS:
			if confirm or up or down:
				_change_item(1 if up else -1)
			elif h:
				item_cursor = posmod(item_cursor + (1 if right else -1), START_ITEMS.size())
				host._sfx(SND_CURSOR)
				return
			else:
				return
		OTH_SPELLS, OTH_SKILLS:
			if not (h or start):
				return
			_toggle(SPELL_KEYS[c] if other_state == OTH_SPELLS else SKILL_KEYS[c])
		OTH_REQUIRE:
			if not (h or start):
				return
			if c == 0:
				s["_Crystal_Required_Count"] = posmod(int(s["_Crystal_Required_Count"])
					+ (1 if start or right else -1), CRYSTAL_COUNT + 1)
			else:
				# Start alone counts down: GM asks for Jump or Right to go up
				s["_Kakusu_Required_Count"] = _cycle1(int(s["_Kakusu_Required_Count"]),
					1 if GameInput.jump_pressed or right else -1, KAKUSU_COUNT)
	host._sfx_file(SND_TYPE_CHR2)


func _change_item(dir: int) -> void:
	var key: String = START_ITEMS[item_cursor][0]
	match item_cursor:
		ITEM_DOLLS:
			s[key] = clampi(int(s[key]) + dir, 0, 4 if int(s["_File_Start_Quest"]) == 1 else 3)
		ITEM_HEART, ITEM_MAGIC:
			s[key] = clampi(int(s[key]) + dir, 1, CONT_MAX)
		_:
			_toggle(key)


## FileSelect_RandoStateSEED_update.gml:63-107
func _tick_seed_edit(host: FileSelect, leave: bool, select: bool, left: bool, right: bool,
		up: bool, down: bool) -> void:
	if leave:
		seed_edit = false
		_combo_e(host)
	elif select or left or right:
		seed_char = posmod(seed_char + (1 if select or right else -1), RandoUI.SEED_CHARS)
		host._sfx(SND_CURSOR)
	elif up or down:
		var v := file_seed(file_num, 1)
		var shift := (RandoUI.SEED_CHARS - 1 - seed_char) << 2
		var nib := posmod(((v >> shift) & 15) + (1 if down else -1), 16)
		change_seed(file_num, (v & ~(15 << shift)) | (nib << shift))
		host._sfx(SND_CONFIRM)


## aud_play_combo1($E)
func _combo_e(host: FileSelect) -> void:
	host._sfx("_ItemDrop")
	host._sfx("_Sword_Beam")


# ------------------------------------------------------------------ layout
func row_y(i: int) -> int:
	var last := i == row_count() - 1
	if state == ST_OTHER:
		match other_state:
			OTH_ITEMS: return PAGE_Y + 16 + (28 if last else 0)
			OTH_SKILLS: return PAGE_Y + i * (RandoUI.PC_H + 8)
			OTH_REQUIRE: return PAGE_Y + i * 16 + (BACK_PAD if last else 0)
	match state:
		ST_MAIN: return PAGE_Y + i * 10 + (4 if i == ST_MAIN_SEED else 10 if last else 0)
		ST_ITEM: return PAGE_Y + i * 10 + (BACK_PAD if last else 0)
		ST_SEED: return PAGE_Y + i * 16 + (BACK_PAD if last else 0)
	return PAGE_Y + i * 12 + (BACK_PAD if last else 0)

const ST_MAIN_SEED := 7         # RandoMAIN_SEED
const ST_MAIN_OTHER := 6


## The menu fairy (FileSelect_udp.gml:62-142)
func fairy_pos() -> Vector2i:
	var x := MAIN_X
	var y := row_y(cursor())
	if state == ST_SEED:
		x = PAGE_X
	elif state == ST_OTHER:
		match other_state:
			OTH_SPELLS: x = PAGE_X
			OTH_ITEMS, OTH_REQUIRE: x = PAGE_X + 4 - 3
			OTH_SKILLS:
				if cursor() < SKILL_KEYS.size():
					y += RandoUI.PC_H >> 1
	return Vector2i(x - 8, y + 1 + 2)


## Everything FileSelect_Draw_Rando.gml draws. `phase` is the flash of the crystal.
func layout(phase := 0) -> Array:
	var title := "RANDO SETTINGS"
	var out := [RandoUI.text(240 - title.length() * 4, TITLE_Y, title, RandoUI.GAME, RandoUI.MENU1),
		RandoUI.bar(FileSelect.XL, TITLE_Y, 6), RandoUI.bar(FileSelect.XL + 224 - 48, TITLE_Y, 6)]
	if state == ST_SEED:
		_layout_seed(out)
	elif state == ST_OTHER and other_state != OTH_MAIN:
		match other_state:
			OTH_ITEMS: _layout_items(out)
			OTH_SPELLS: _layout_spells(out)
			OTH_SKILLS: _layout_skills(out)
			OTH_REQUIRE: _layout_require(out, phase)
	else:
		_layout_rows(out)
	_layout_description(out)
	return out


func _layout_rows(out: Array) -> void:
	var rows := rows_for_state()
	var items := _on("_Randomize_Item_Locations")
	var enemies := int(s["_Randomize_Enemy_Method"]) != 0 or _on("_Randomize_Enemy_Spawner") \
		or _on("_Randomize_Enemy_ENIGMA")
	for i in rows.size():
		var row: Array = rows[i]
		var pal: Array = RandoUI.MENU1 if i == cursor() else RandoUI.MENU2
		var label := pal
		if (state == ST_ITEM and i >= 1 and i <= 6 and not items) \
				or (row[1] == "diff" and not enemies):
			label = RandoUI.DARK3
		out.append(RandoUI.text(MAIN_X, row_y(i), row[0], RandoUI.FONT2, label))
		if state == ST_MAIN and i == ST_MAIN_SEED:
			out.append_array(RandoUI.seed_icons(MAIN_X + 40, row_y(i) + 3, file_seed(file_num, 1)))
		var v := value_text(i)
		if v.is_empty():
			continue
		# numbers go with the label, the others are dark while they are off
		var lit := label
		if row[1] in ["tog", "zelda", "meth"] and int(s[row[2]]) < 1 \
				or (row[1] == "sub" and not is_on(i)) \
				or (row[1] == "meth" and not enemies):
			lit = RandoUI.DARK3
		if row[2] is String and row[2] == "_ForceQuitPenalty":
			lit = RandoUI.DARK3 if _on("_ForceQuitPenalty") else pal
		_value(out, row_y(i), v, lit)


## The values end at x 330: right of VALUE_XR - width, then left to a multiple of 6.
static func _value(out: Array, y: int, v: String, pal: Array) -> void:
	var x := VALUE_XR - v.length() * 6
	out.append(RandoUI.text(x - x % 6, y, v, RandoUI.FONT2, pal))


func value_text(i: int) -> String:
	var row: Array = rows_for_state()[i]
	match str(row[1]):
		"sub":
			if state == ST_MAIN and i < ST_MAIN_OTHER:
				return "ON" if is_on(i) else "OFF"
		"tog":
			if row[2] == "_LimitObscure":
				return "YES" if _on(row[2]) else "NO"
			return "ON" if _on(row[2]) else "OFF"
		"zelda":
			return ["OFF", "FLUTE", "ALLKEY", "JUMP TOWN"][int(s[row[2]])]
		"meth":
			return ["OFF", "SPAWNS", "TYPES"][int(s[row[2]])]
		"dark", "diff", "quest", "level":
			return str(int(s[row[2]]))
	return ""


func _layout_items(out: Array) -> void:
	var y := row_y(0)
	for i in START_ITEMS.size():
		var it: Array = START_ITEMS[i]
		var n := int(s[it[0]])
		var pal: Array = RandoUI.ORG
		if i == ITEM_DOLLS:
			pal = RandoUI.PC1
		elif i == ITEM_HEART:
			pal = RandoUI.RED
		var def := n == (CONT_MIN if i >= ITEM_HEART else 0)
		out.append(RandoUI.spr(it[2], y, it[1], RandoUI.DARK0 if def else pal))
		if cursor() == 0 and item_cursor == i:
			out.append(RandoUI.spr(it[2], y + 8 + 3 + 4, "spr_arrow_6_up", RandoUI.MENU1))
		if i >= ITEM_DOLLS:
			out.append(RandoUI.text(it[2] - 3, y - 16, str(n), RandoUI.FONT2,
				RandoUI.DARK0 if def else RandoUI.MENU1))
	out.append(RandoUI.text(PAGE_X, row_y(1), "BACK", RandoUI.GAME, _row_pal(1)))


func _row_pal(i: int) -> Array:
	return RandoUI.MENU1 if i == cursor() else RandoUI.MENU2


func _layout_spells(out: Array) -> void:
	for i in SPELL_KEYS.size():
		var key: String = SPELL_KEYS[i]
		out.append(RandoUI.text(PAGE_X, row_y(i), key.trim_prefix("_File_Start_"),
			RandoUI.FONT2, _row_pal(i)))
		_value(out, row_y(i), "ON" if _on(key) else "OFF",
			_row_pal(i) if _on(key) else RandoUI.DARK3)
	out.append(RandoUI.text(PAGE_X, row_y(8), "BACK", RandoUI.FONT2, _row_pal(8)))


func _layout_skills(out: Array) -> void:
	for i in SKILL_KEYS.size():
		out.append(RandoUI.link(MAIN_X + (RandoUI.PC_W >> 1), row_y(i) + (RandoUI.PC_H >> 1),
			[RandoUI.POSE_STAB_DOWN, RandoUI.POSE_STAB_UP][i],
			RandoUI.PC1 if _on(SKILL_KEYS[i]) else RandoUI.DARK1))
	out.append(RandoUI.text(MAIN_X, row_y(2), "BACK", RandoUI.FONT2, _row_pal(2)))


func _layout_require(out: Array, phase: int) -> void:
	out.append(RandoUI.spr(PAGE_X + 5, row_y(0) + 4, "spr_Crystal_1a", RandoUI.FLASH[phase]))
	out.append(RandoUI.text(PAGE_X + 20, row_y(0) + 1, "*", RandoUI.GAME, _row_pal(0)))
	out.append(RandoUI.text(PAGE_X + 32, row_y(0) + 1, str(int(s["_Crystal_Required_Count"])),
		RandoUI.GAME, _row_pal(0)))
	out.append_array(RandoUI.kakusu(PAGE_X + 8, row_y(1)))
	out.append(RandoUI.text(PAGE_X + 20, row_y(1), "*", RandoUI.GAME, _row_pal(1)))
	out.append(RandoUI.text(PAGE_X + 32, row_y(1), str(int(s["_Kakusu_Required_Count"])),
		RandoUI.GAME, _row_pal(1)))
	out.append(RandoUI.text(PAGE_X, row_y(2), "BACK", RandoUI.GAME, _row_pal(2)))


func _layout_seed(out: Array) -> void:
	for i in SEED_ROWS.size():
		out.append(RandoUI.text(PAGE_X, row_y(i), SEED_ROWS[i][0], RandoUI.GAME,
			RandoUI.DARK3 if seed_edit and i != 0 else _row_pal(i)))
	var x := PAGE_X + 80 + 4
	out.append_array(RandoUI.seed_icons(x, PAGE_Y + 2 + 3, file_seed(file_num, 1)))
	if seed_edit:
		out.append(RandoUI.spr(x + 12 * seed_char, PAGE_Y + 2 + 16 + 6 - 4, "spr_arrow_6_up",
			RandoUI.MENU1))


## The text on the left (FileSelect_Draw_Rando.gml:440-546): the row of MAIN, a line, the
## row of the page and its description. The pages of OTHER keep the texts of the row that
## opened them; START ITEMS describes the item.
func _layout_description(out: Array) -> void:
	var main: Array = MAIN_ROWS[cursors[ST_MAIN]]
	var y := _headline(out, main[0])
	var cells := main
	if state != ST_MAIN:
		cells = rows_for_state()[cursors[state]]
		y = RandoUI.wrapped(out, DESC_XL, DESC_XR, y, cells[0], RandoUI.FONT2_1,
			RandoUI.MENU1) + 10
	if state == ST_OTHER and other_state == OTH_ITEMS:
		cells = START_ITEMS[item_cursor]
	_paragraphs(out, y, cells)


static func _headline(out: Array, title: String) -> int:
	var y := RandoUI.wrapped(out, DESC_XL, DESC_XR, 10, title, RandoUI.FONT2_1, RandoUI.MENU1) + 2
	out.append(RandoUI.text(DESC_XL, y, "-".repeat(20), RandoUI.FONT2, RandoUI.MENU1))
	return y + 8


static func _paragraphs(out: Array, y: int, cells: Array) -> void:
	for i in range(3, cells.size()):
		y = RandoUI.wrapped(out, DESC_XL, DESC_XR, y, cells[i], RandoUI.FONT2,
			RandoUI.MENU1) + 10


## The same for a row of the REGISTER page
static func describe(out: Array, row: Array) -> void:
	_paragraphs(out, _headline(out, row[0]), row)


func draw(host: FileSelect) -> void:
	RandoUI.paint(host, layout((host.counter1 >> 1) & 3))
