class_name RandoData
## The randomizer runtime-overlay provider (RANDOMIZER_PLAN R1, task #200).
##
## GM model (leader-read, session 37): the generator writes a per-slot sidecar
## `<prefix>_Rando_Data.txt` = {"_Quest<NN>_Rando_Data": json_encode(overlay),
## ...} (Rando_randomize_file.gml:63-83; quests MERGE into one file). On load,
## file_load.gml:78-125 picks the active quest's submap into `f.dm_rando`; 49
## consumer sites then read it with the val(ds_map_find_value(...), default)
## idiom, and a load-time APPLY pass copies table classes into live globals
## (file_load.gml:144-262). The port mirrors both lanes here:
##   - `rd(key, default)`  = the lazy consumer idiom
##   - `apply_on_load()`   = the load-time table applies (the slice whose port
##     tables exist today: level costs + the item-placement override map;
##     enemy HP/damage/XP land in R4, `_Spell_Cost` is gated on the MP-units
##     question — RANDOMIZER_PLAN "R0 results #9")
## Sidecar naming is the port dialect `user://save_<n>_Rando_Data.txt`
## (GM prefixes per slot via dl_FILE_NAME_PREFIX). An empty overlay = today's
## behavior everywhere (the 2026-07-04 no-op-provider seam goes live).
##
## SETTINGS GATES: GM double-gates each apply on the save file's
## `_Save_File_Settings` map. The port has no per-file settings store until
## the R6 UI, so applies gate on ROW PRESENCE — behavior-equal for
## generator-produced overlays (the generator only writes rows for enabled
## randomizers). Switch to settings gates when R6 lands (plan R0 results #9).

static var overlay := {}              ## f.dm_rando (the ACTIVE quest's map)
static var full := {}                 ## f.dm_rando_full (all quests, raw)
static var tileset := {}              ## _RandoDungeonTilesetData (R5 consumer)
static var spawn_item_override := {}  ## <spawn_dk> -> item id (dm_spawn lane)
static var item_spawn_dk := {}        ## item id -> <spawn_dk> (reverse)
static var debug_file := ""           ## --rando-file=PATH boot override
static var debug_settings := {}       ## --rando-gen/-file session settings
                                      ## (applied over SaveGame.file_settings
                                      ## after load — the slot JSON stays
                                      ## untouched so soak cleanup = sidecars)

## g_Create dl_Spell_STR order (bit = 1 << index): name -> spell bit, the
## dm_Spell `_Bit<name>` table the spell-location apply reads
## (file_load.gml:224).
const SPELL_BITS := {"_PROTECT": 1, "_JUMP": 2, "_HEAL": 4, "_FAIRY": 8,
	"_FIRE": 16, "_REFLECT": 32, "_ENIGMA": 64, "_THUNDER": 128,
	"_SUMMON": 256}


# ------------------------------------------------- the RANDO OPTIONS states
## g_Create.gml:445-630. They belong to the game, not to a file: making a file sets
## them from its settings (latch_generated), the RANDO OPTIONS page changes them, and
## save_game_pref.gml:25-32 keeps them in the preferences.
const STATE_DEFAULTS := {"marks": 0, "palette": 0, "enemies": 1, "ow_tsrc": 0,
	"scenes": 0, "hints": 0, "tilesets": 0, "map_keys": 0}
const STATE_PREFS := {"marks": "_Overworld_Mark_Acquired", "palette": "_Rando_Palette",
	"enemies": "_Rando_Enemy", "ow_tsrc": "_Rando_Overworld_TSRC",
	"scenes": "_Rando_Scene", "hints": "_Rando_Hint",
	"tilesets": "_Rando_Dungeon_Tileset_", "map_keys": "_Map_Show_Key"}
## Empty as long as nothing has set them (preferences of an older version): the states
## then follow the settings of the loaded file.
static var states := {}
static var _debug_own := false        ## a state was changed under --rando-gen / --rando-file

## g.RandoPalette_state as the last room start or change of skin saw it, for Link's
## colours; -1 = as it is now.
static var pc_palette := -1
## Overworld.RandoTSRC_active (Overworld_Step.gml:17): only a step of the overworld sets
## it, so a visit starts with the look the last one ended with.
static var ow_tsrc_active := false
## Spawn datakeys of the torches lit for good by torch_rows.
static var lit_torches := {}


static func _derived() -> bool:
	return states.is_empty() or (debug_file != "" and not _debug_own)


static func state(id: String) -> int:
	if not _derived():
		return int(states[id])
	match id:
		"palette":
			return 2 if SaveGame.setting("_Randomize_Palette") else 0
		"scenes":
			return SaveGame.setting("_Randomize_Scene")
		"ow_tsrc":
			return SaveGame.setting("_Randomize_Overworld_Biome",
				int(overlay.has("_Overworld_TSRC_Randomized")))
		"tilesets":
			return SaveGame.setting("_Randomize_Dungeon_Tileset_", 1)
		"hints":
			return 1 if SaveGame.setting("_Item_Location_Hint") \
				or SaveGame.setting("_Zelda_Hint") else 0
	return int(states.get(id, STATE_DEFAULTS[id]))


static func set_state(id: String, v: int) -> void:
	var now := {}
	for k in STATE_DEFAULTS:
		now[k] = state(k)
	now[id] = v
	states = now
	_debug_own = debug_file != ""


## What the generator leaves behind for every file it makes: _overworld_biomes.gml:8,
## _scenes.gml:9, _dungeon_tilesets.gml:10, _palettes.gml:4-5, _enemies.gml:10-12 and
## Rando_generate.gml:1501-1504 (the hints only with shuffled items).
static func latch_generated(setts: Dictionary) -> void:
	for k in STATE_DEFAULTS:
		states[k] = int(states.get(k, STATE_DEFAULTS[k]))
	states.ow_tsrc = signi(int(setts.get("_Randomize_Overworld_Biome", 0)))
	states.scenes = signi(int(setts.get("_Randomize_Scene", 0)))
	states.tilesets = signi(int(setts.get("_Randomize_Dungeon_Tileset_", 0)))
	states.palette = 2 if int(setts.get("_Randomize_Palette", 0)) else 0
	if int(setts.get("_Randomize_Enemy_Method", 0)):
		states.enemies = 1
	if int(setts.get("_Randomize_Item_Locations", 0)):
		states.hints = 1 if int(setts.get("_Item_Location_Hint", 0)) \
			or int(setts.get("_Zelda_Hint", 0)) else 0


static func states_to_prefs(data: Dictionary) -> void:
	for k in states:
		data[STATE_PREFS[k]] = states[k]


## load_game_pref.gml:113-140: a key that is not there leaves its state alone.
static func states_from_prefs(data: Dictionary) -> void:
	states = {}
	for k in STATE_PREFS:
		if data.has(STATE_PREFS[k]):
			if states.is_empty():
				states = STATE_DEFAULTS.duplicate()
			states[k] = int(data[STATE_PREFS[k]])


static func active() -> bool:
	return not overlay.is_empty()


## The GM consumer idiom: val(ds_map_find_value(f.dm_rando, key), default).
static func rd(key: String, def = null):
	return overlay.get(key, def)


static func clear() -> void:
	overlay = {}
	full = {}
	tileset = {}
	spawn_item_override = {}
	item_spawn_dk = {}
	hints_recorder = {}
	pc_palette = -1
	lit_torches = {}
	Player.reset_xp_table()
	StatTables.reset()


static func sidecar_path(slot: int) -> String:
	return "%ssave_%d_Rando_Data.txt" % [SaveGame.dir, slot]


static func tileset_path(slot: int) -> String:
	return "%ssave_%d_RandoDungeonTilesetData.txt" % [SaveGame.dir, slot]


# ------------------- R5 S3: dungeon-tileset sidecar consumers (task #207)
## GM loads the sidecar into f.dm_rando_dungeon_tileset — a SEPARATE map
## from f.dm_rando (file_load.gml:79-95); `tileset` is the port's copy.
## (Spawner_Drop_init2:62 reads `_Rando_Tileset_` out of f.dm_rando where
## those rows never land — a GM dead read; the drip-source overdraw does
## NOT follow the swap and the port mirrors that by omission.)

## global.RandoDungeonTilesets_enabled (scene_enter_add_tiles.gml:346-395: the banks and
## the wall styles).
static func dungeon_tilesets_active() -> bool:
	if tileset.is_empty() or state("tilesets") == 0:
		return false
	for k in tileset:
		if str(k).begins_with("_Rando_Tileset_"):
			return true
	return false


## scene_enter_add_tiles.gml:393 — swap a dungeon tileset bank by name.
## GM rows store the INT bg id; a picture of custom_dungeon_graphics has its file name there.
## Unknown values (a picture that is gone) fall through to the original.
static func dungeon_tileset_swap(ts_name: String) -> String:
	var v = tileset.get("_Rando_Tileset_" + ts_name)
	if v == null:
		return ts_name
	if v is String and not str(v).is_valid_int():
		return v if TileDB.has_scene_tileset(v) else ts_name
	return str(RandoGen.BG_TS_NAME.get(int(v), ts_name))


## scene_enter_add_tiles.gml:106-125 — the `_WallStyle0<style><file>` grid
## (port dialect {"w","h","sheets","cells"}; GM's ds_grid_write string
## dialect is NOT parsed, a recorded deviation).
static func wall_style_grid(style: int, file_name: String) -> Dictionary:
	var v = tileset.get("_WallStyle0%d%s" % [style, file_name])
	return v if v is Dictionary else {}


## scene_enter_add_tiles.gml:346/:354 — the per-layer marker gate. GM checks
## the RUNTIME census copy in global.dm_scene_wall_data; the port generator
## writes the same keys into the sidecar (the GM generator does too, :250),
## so the sidecar row IS the census here.
static func wall_style_marker(style: int, file_name: String, layer: String) -> bool:
	return tileset.has("_WallStyle0%d%s%s" % [style, file_name, layer])


# ------------------- R5 S6: OW biome tsrc remap (task #207, dev lane)
## file_load.gml:224-231 loads `_Overworld_TSRC_Randomized` (a json map of
## hex_str((4<<8)|tsrc) -> int) into OVERWORLD.dm_Rando_TSRC. A file without the row leaves
## the last file's map there: nothing else clears it, as Overworld_Room_Start.gml:71-76 is
## behind the room_type "C" exit of :6 and so never sees the file select.
static var _ow_tsrc_cache := {}
static var _ow_tsrc_key := ""


static func ow_tsrc_map() -> Dictionary:
	var raw := str(rd("_Overworld_TSRC_Randomized", ""))
	if raw != "" and raw != _ow_tsrc_key:
		_ow_tsrc_key = raw
		var d = JSON.parse_string(raw)
		_ow_tsrc_cache = d if d is Dictionary else {}
	return _ow_tsrc_cache


## Overworld_Step.gml:17, at the head of each step.
static func step_ow_tsrc() -> void:
	ow_tsrc_active = state("ow_tsrc") != 0 and not ow_tsrc_map().is_empty()


## The shared remap idiom (refresh_tiles:40-47 / enc_spawn_update:37-44 /
## enc_inst_update:159-166): full value in, `(val >> 2) << 2` out (the low-2
## variant bits mask; page bits survive). -1 = no remap for this cell.
static func ow_tsrc_remap(full_val: int) -> int:
	if not ow_tsrc_active:
		return -1
	var m := ow_tsrc_map()
	var v = m.get(RandoGen.hex_even(full_val))
	if v == null:
		return -1
	return (int(v) >> 2) << 2


# ------------------- R5 S1: scene indirection (task #207, dev lane)
## g_Room_Start.gml:141-147 gates the nine scene_used reads on
## global.SceneRando_enabled. Returns rm unless the overlay carries
## `_SceneRando_Scene_Randomized<rm>` (the row string).
static func scene_swap(rm: String) -> String:
	if state("scenes") == 0:
		return rm
	var v = rd("_SceneRando_Scene_Randomized" + rm)
	return str(v) if v != null else rm


## file_load.gml:78-125: clear, read the sidecars, select the active quest's
## overlay. `--rando-file` (debug_file) substitutes the overlay source so
## hand-written overlays are testable before the generator exists (plan R1).
static func load_for_slot(slot: int, quest: int) -> void:
	clear()
	var path := debug_file if debug_file != "" else sidecar_path(slot)
	var found := _parse_overlay(SaveGame.read_json(path), quest)
	# the found-hint recorder rides the sidecar TOP level, not a quest
	# overlay (file_load.gml:126-137: clear + json_decode `_Found_Hint`)
	var enc = full.get("_Found_Hint")
	if enc is String:
		var dec = SaveGame.parse_dict(enc)
		if dec != null:
			hints_recorder = dec
	tileset = SaveGame.read_json(tileset_path(slot))
	if not found and debug_file == "" and SaveGame.needs_world() and SaveGame.file_seeds.has(1):
		_rebuild(slot, quest)
	# Debug lanes (--rando-gen / --rando-file) run without a slot settings
	# snapshot: overlay the session settings so the GM-exact gates fire.
	if not debug_settings.is_empty():
		for k in debug_settings:
			SaveGame.file_settings[str(k)] = int(debug_settings[k])
	apply_on_load()
	if active():
		print("RANDO overlay loaded (%d rows, quest %d, %s)" %
			[overlay.size(), quest, path])


## The world file is missing, unreadable or without the running quest. The original plays on
## in the normal world, with places taken there that are none here. One seed builds one world,
## so it is made again and played even when it cannot be written. Hints found so far are kept
## when the rest of the file is readable; otherwise the townspeople tell them again.
static func _rebuild(slot: int, quest: int) -> void:
	print("RANDO world of file %d is missing: built again from its seed" % slot)
	var w := RandoGen.build_world(slot, int(SaveGame.file_seeds[1]), [quest], SaveGame.file_settings)
	RandoGen.write_world(slot, w)
	_parse_overlay(w.full, quest)
	tileset = JSON.parse_string(JSON.stringify(w.tileset))      # numbers as from the file


## The sidecar's `_Quest<NN>_Rando_Data` value is a JSON-ENCODED STRING in GM
## (nested json_encode); hand-written port overlays may inline a dict — both
## are accepted. A file that is itself just a flat dict (no quest wrapper) is
## taken as the overlay directly (hand-written convenience). False: no world for this quest.
static func _parse_overlay(parsed: Dictionary, quest: int) -> bool:
	var found := false
	full = parsed
	var qkey := "_Quest%02X_Rando_Data" % quest
	if full.has(qkey):
		var v = full[qkey]
		if v is String:
			var inner = SaveGame.parse_dict(v)
			if inner != null:
				overlay = inner
				found = true
		elif v is Dictionary:
			overlay = v
			found = true
	elif not _has_quest_wrapper(full):
		overlay = full
		found = not full.is_empty()
	# Files made before 2026-12-24: the raft took a number in _EastA_76, and the
	# palace shuffle moved the way out of the end game (Rando_generate.gml:531).
	var sea := "_EastA_76_PRIO02_Item_ID_Randomized"
	if overlay.has(sea):
		overlay[sea.replace("PRIO02", "PRIO01")] = overlay[sea]
		overlay.erase(sea)
	overlay.erase("_PalcG_3600_goto_reen")
	overlay.erase("_PalcG_3600_OWRC")
	return found


static func _has_quest_wrapper(d: Dictionary) -> bool:
	for k in d:
		if str(k).begins_with("_Quest") and str(k).ends_with("_Rando_Data"):
			return true
	return false


## The load-time applies (file_load.gml:144-262). Resets the mutable tables
## first so switching save files never leaks a previous overlay
## (FileSelect_Main_update:25-35 copies every live table from *_DEFAULT
## before file_load — same model). Every apply gates on the file's
## `_Save_File_Settings` snapshot (SaveGame.setting — GM-exact since R4a;
## the R1 presence-gate deviation is retired).
static func apply_on_load() -> void:
	Player.reset_xp_table()
	StatTables.reset()
	spawn_item_override = {}
	item_spawn_dk = {}
	if not active():
		return
	ow_tsrc_map()
	# _Enemy_HP<i> -> dl_HP (file_load.gml:144-153). NO fallback — GM's bare
	# val() writes 0 for a missing row; the generator writes EVERY index
	# (Rando_randomize_enemies:200-218), so zeros only mean authored zeros.
	if SaveGame.setting("_Randomize_Enemy_HP"):
		StatTables.ensure_live_hp()
		for i in StatTables.dl_hp.size():
			StatTables.dl_hp[i] = int(rd("_Enemy_HP%02X" % i, 0))
	# _Enemy_Damage<x><y> -> the damage grid (:154-169; x = level_lif-1 0-8,
	# y = attack_level 0-15, PC_take_damage:26). Falls back to the current
	# cell for a missing row.
	if SaveGame.setting("_Randomize_Enemy_Damage"):
		StatTables.ensure_live_damage()
		for x in 9:
			for y in 16:
				var dv = rd("_Enemy_Damage%02X%02X" % [x, y])
				if dv != null:
					StatTables.enemy_damage[y][x] = int(dv)
	# _Level_Cost<col><row> -> dg_xp_next (:170-183; falls back to current).
	if SaveGame.setting("_Randomize_Level_Cost"):
		for i in Player.dg_xp_next.size():
			for j in Player.dg_xp_next[i].size():
				var v = rd("_Level_Cost%02X%02X" % [i, j])
				if v != null:
					Player.dg_xp_next[i][j] = int(v)
	# _XP<i> -> dl_XP (:184-193). NO fallback, like the HP lane.
	if SaveGame.setting("_Randomize_XP"):
		StatTables.ensure_live_xp()
		for i in StatTables.dl_xp.size():
			StatTables.dl_xp[i] = int(rd("_XP%02X" % i, 0))
	# _Spell_Cost<i><j> -> dg_spell_cost (:194-213): only NONZERO rows land,
	# each clamped by the spell's `_Rando_Cost_Max` (init_data_spells_1a:
	# 104-114). Column i's spell bit = sign(i) << max(i-1, 0).
	if SaveGame.setting("_Randomize_Spell_Cost"):
		StatTables.ensure_live_spell_cost()
		for i in 10:
			var spell_bit := (1 << (i - 1)) if i > 0 else 0
			for j in 9:
				var cv := int(rd("_Spell_Cost%02X%02X" % [i, j], 0))
				if cv != 0:
					var cap := int(StatTables.SPELL_COST_RANDO_MAX.get(spell_bit, cv))
					StatTables.spell_cost[i][j] = mini(cv, cap)
	# item placements -> the spawn override map (:233-247; GM copies into
	# g.dm_spawn — the port's populate/item paths consult this map instead).
	# Spell locations carry the literal "undefined" spawn dk (their rows
	# never resolve one, init_location_data:1530-1532) — GM writes that
	# garbage row into dm_spawn where nothing reads it; skip it.
	if SaveGame.setting("_Randomize_Item_Locations"):
		var count := int(rd("_Total_Location_Count", 0))
		for i in range(1, count + 1):
			var dk1 := "_Location%02X" % i
			var sdk = rd(dk1 + "_Spawn_Datakey")
			var item = rd(dk1 + "_Item_ID_Randomized")
			if sdk != null and item != null and str(sdk) != "undefined":
				spawn_item_override[str(sdk)] = str(item)
				item_spawn_dk[str(item)] = str(sdk)
	# THE RE-CLAMP (:248-262): whenever spell-location OR item-location OR
	# spell-cost rando is on, EVERY grid cell clamps to its `_Rando_Cost_Max`
	# — item rando ALONE caps all vanilla costs (GM quirk, kept: the
	# progression solver counts on spells being affordable).
	if SaveGame.setting("_Randomize_Spell_Locations") \
			or SaveGame.setting("_Randomize_Item_Locations") \
			or SaveGame.setting("_Randomize_Spell_Cost"):
		StatTables.ensure_live_spell_cost()
		for i in 10:
			var spell_bit2 := (1 << (i - 1)) if i > 0 else 0
			for j in 9:
				var cur := int(StatTables.spell_cost[i][j])
				var cap2 := int(StatTables.SPELL_COST_RANDO_MAX.get(spell_bit2, cur))
				StatTables.spell_cost[i][j] = mini(cur, cap2)


## The wise-man spell-location override (file_load.gml:214-231): under
## `_Randomize_Spell_Locations` the town's wise man teaches the overlay's
## `<town>_Spell` instead of the authored bit (GM rewrites the spawn's
## `_Spell_Bit<dk>`; the port resolves at populate — main.gd's NPC lane).
static func wizard_spell_bit(town: String, authored: int) -> int:
	if authored <= 0 or town == "" \
			or not SaveGame.setting("_Randomize_Spell_Locations"):
		return authored
	var nm = rd(town + "_Spell")
	if nm == null:
		return authored
	return int(SPELL_BITS.get(str(nm), authored))


## The room-start enemy swap read (g_Room_Start_1a:60-70): GM gates on the
## SETTINGS row `_Randomize_Enemy_Method` (default(1) = per-SPAWN key, 2 =
## per-TYPE key). When the file has no settings snapshot (hand-written
## overlays / pre-R4a sidecars) the overlay's own echo row — written by the
## generator itself, Rando_randomize_enemies:9 — carries the method
## (recorded port dialect). Returns the substituted OBJVER or "" (no swap).
static func enemy_swap_objver(spawn_dk: String, objver: String) -> String:
	if not state("enemies"):                    # global.EnemyRando_enabled (:93)
		return ""
	var method := SaveGame.setting("_Randomize_Enemy_Method") \
		if SaveGame.file_settings.has("_Randomize_Enemy_Method") \
		else int(rd("_Randomize_Enemy_Method", 0))
	if method == 0:
		return ""
	var sub
	if method == 2:
		sub = rd("_Randomize_Enemy_Type" + objver + "_OBJVER" + "_Randomized")
	else:
		sub = rd("_Randomize_Enemy_Spawn" + spawn_dk + "_OBJVER" + "_Randomized")
	return str(sub) if sub != null else ""


## global.EnemyRando_enabled together with the file's method
static func enemy_method_on() -> bool:
	return state("enemies") != 0 and SaveGame.setting("_Randomize_Enemy_Method") != 0


## g_Room_Start_2.gml:204-245: these dark rooms can be crossed without a light only
## against their own enemies.
const LIT_WITH_ENEMY_RANDO := ["_WestA_7", "_WestA_2D", "_EastA_8", "_PalcA_3", "_PalcA_7",
	"_PalcA_8", "_PalcA_A"]

## The torches of a dark room, g_Room_Start_2.gml:36-375. `rows` carry `_sdk`; `candle` = the
## light Link brings. `spot` = where he comes in, as the scene shown has it: x, y in pixels and
## the exit's side. `host` = the room's own rows when another scene is shown in it, else empty.
## A torch once lit here stays so (dm_spawn `_Lit`).
static func torch_rows(room: String, rows: Array, candle: int, spot: Dictionary,
		swapped := false, host: Array = []) -> Array:
	var light := candle
	var out: Array = []
	var prio := 0
	for r in host if swapped else rows:
		prio += int(r.get("trigger", "PRIO") == "PRIO")
	if swapped:                                                   # :85-190
		var unlit := 0
		var n := 0
		for r in host:
			if light >= 2:
				break
			if not _is_torch(r):
				continue
			var lit: bool = r.get("lit", false) or lit_torches.has(r["_sdk"])
			var at := entry_torch_xy(spot, n)
			n += 1
			if lit or unlit < 2 - light:
				var t: Dictionary = r.duplicate()
				t.merge({"x": at.x, "y": at.y, "lit": lit, "_pr": room, "_pi": int(r["_ai"]),
					"_ovr": false}, true)
				out.append(t)
				light += int(lit)
				unlit += int(not lit)
		out.append_array(rows.filter(func(r): return not _is_torch(r)))
	else:                                                         # :41-83
		for r in rows:
			if lit_torches.has(r["_sdk"]):
				r = r.duplicate()
				r["lit"] = true
			out.append(r)
			if _is_torch(r) and r.get("lit", false) \
					and str(r.get("quest", "0102")).contains("%02X" % SaveGame.quest_num):
				light += int(r.get("brightness", 1))
	if light <= 0 and room in LIT_WITH_ENEMY_RANDO and (swapped or enemy_method_on()):
		for i in out.size():                                      # :217-238
			if light < 2 and _is_torch(out[i]):
				lit_torches[out[i]["_sdk"]] = true
				out[i] = out[i].duplicate()
				out[i]["lit"] = true
				light += 1
		if light <= 0:                                            # :241-303
			out.append_array(_entry_torches(room, spot, prio, true))
			light = 2
	if light <= 0 and swapped and not out.any(_is_torch):         # :312-375
		out.append_array(_entry_torches(room, spot, prio, false))
	return out


static func _is_torch(r: Dictionary) -> bool:
	return str(r.get("obj", "")).begins_with("Torch")


static func _entry_torches(room: String, spot: Dictionary, prio: int, lit: bool) -> Array:
	var out := []
	for i in 2:
		var at := entry_torch_xy(spot, i)
		out.append({"obj": "TorchA", "id": 219, "ver": 1, "x": at.x, "y": at.y, "trigger": "PRIO",
			"lit": lit, "_sdk": "%s_PRIO%02X" % [room, prio + i], "_pr": room,
			"_pi": 1000 + prio + i, "_ovr": false})
	return out


## The n-th torch by the entry (:119-131)
static func entry_torch_xy(spot: Dictionary, n: int) -> Vector2i:
	var at := Vector2i(int(spot.x), int(spot.y))
	match int(spot.side):
		0: return at + Vector2i(-0x0C - 0x1C * n, 8)
		1: return at + Vector2i(-0x30 - 0x1C * n, 8)
		2: return at + Vector2i(0x30 + 0x1C * n, 8)
		4: return at + Vector2i(4, -0x20 * n)
		8: return at + Vector2i(4, 0x20 * n)
	return at


# -------------------------------------------------- R4 swap-tail helpers
static var _enemy_data := {}
static var _type_obj := {}


## The ENIGMA/Dripper runtime tier roll (update_spell_effects:108-130 /
## update_Drop:12-33): rare high tiers — 1/128 tier 4, 1/64 tier 3, 1/8
## tier 2 — each only when the file's difficulty setting allows; the bucket
## must hold COUNT > 1 entries or the vanilla target stands. Runtime RNG
## (GM's un-seeded irandom), not the generator stream. Returns
## [obj_name, ver] or [] (keep vanilla).
static func pool_roll(family: String) -> Array:
	var dmax := SaveGame.setting("_Randomize_Enemy_Difficulty", 1)
	var d := 0
	if d == 0 and dmax >= 4 and GmEngineRng.irandom(127) == 0:
		d = 4
	if d == 0 and dmax >= 3 and GmEngineRng.irandom(63) == 0:
		d = 3
	if d == 0 and dmax >= 2 and GmEngineRng.irandom(7) == 0:
		d = 2
	d = clampi(d, 1, int(enemy_data().get("difficulty_max", 4)))
	var bucket: Array = enemy_data().get(family, {}).get(str(d), [])
	if bucket.size() > 1:
		var pick: Dictionary = bucket[GmEngineRng.irandom(bucket.size() - 1)]
		return [str(pick.get("obj", "")), int(pick.get("ver", 1))]
	return []


## data/rando_enemies.json (extract_rando_enemy.py) — pools/tiers/go_prop.
static func enemy_data() -> Dictionary:
	if _enemy_data.is_empty():
		var f := ModFiles.open("res://data/rando_enemies.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_enemy_data = d
	return _enemy_data


## dm_go_prop `<name>_Width/_Height` (data_go_prop1:9-10 = the placement
## sprite dims; val() default 16 like g_Room_Start_1a:21-22/:95-99).
static func go_prop_size(obj_name: String) -> Vector2i:
	var gp: Dictionary = enemy_data().get("go_prop", {}).get(obj_name, {})
	return Vector2i(int(gp.get("w", 16)), int(gp.get("h", 16)))


## The kind a spawn row is numbered under in its datakey (`<room>_PRIO03`).
## data_Platform.gml files its rows as `_Platform<nn>`, apart from the others.
static func spawn_class(row: Dictionary) -> String:
	return "Platform" if str(row.get("obj", "")).begins_with("Platform") \
		else str(row.get("trigger", "PRIO"))


## Item id -> [Itm object name, ver] (g_Room_Start_1a:39-47: type via the
## id, object via dm_ITEM `<type>_Object`, ver via dm_spawn `<id>_Version`
## — the port overlay carries `<id>_Version` rows, generator dialect).
## Longest-prefix type match: _HEART<i><j>, _1UP<n>, _KEY<d><n>, and the _HEARTV<n>
## of files made before 2026-12-24.
static func item_object_for(item_id: String) -> Array:
	if _type_obj.is_empty():
		for k in RandoGen.ITEM_TYPES:
			var t := str(RandoGen.ITEM_TYPES[k])
			if not _type_obj.has(t):
				_type_obj[t] = k
	var best := ""
	for t in _type_obj:
		if item_id.begins_with(str(t)) and str(t).length() > best.length():
			best = str(t)
	if best == "":
		return []
	return [str(_type_obj[best]), int(rd(item_id + "_Version", 1))]


# ------------------------------------------------------------- R6b hints
## The found-hint recorder (GM g.dm_RandoHintsRecorder). Cleared on load
## (file_load:126) and hydrated from the sidecar's top-level `_Found_Hint`
## JSON string; SaveGame.save() merges it back (file_save:101-118).
static var hints_recorder := {}

## global.RandoHints_enabled
static func hints_enabled() -> bool:
	return state("hints") != 0

## NPC hint lane gate (NPC_init2:314 / update_Dialogue:139 /
## g_Room_Start:1043): enabled && item rando.
static func npc_hints_active() -> bool:
	return hints_enabled() and SaveGame.setting("_Randomize_Item_Locations") != 0

## Zelda hint lane gate (update_Dialogue:133 / Zelda_init2:30).
static func zelda_hint_active() -> bool:
	return hints_enabled() and SaveGame.setting("_Zelda_Hint") != 0

## The NPC's live hint number: 0 when none or already found
## (NPC_init2:324-328; NPC_udp_2 clears it the same way).
static func hint_num_for(dlg_key: String) -> int:
	if not npc_hints_active():
		return 0
	var n := int(rd("_Rando_Hint" + dlg_key + "_Hint_Num", 0))
	if n != 0 and hints_recorder.has("_Hint" + _h2(n) + "_Dialogue"):
		return 0
	return n

static func _h2(n: int) -> String:
	return "%02X" % n

## First-read recorder write (update_Dialogue:161-197): append the 2-hex num
## to `_Found_Hint_Num`, store the shown dialogue (`<`/`>` -> spaces), the
## item, and the Text01/Text02 split around the item word.
static func record_hint_found(dlg_dk: String, shown_dialogue: String) -> void:
	var n := int(rd("_Rando_Hint" + dlg_dk + "_Hint_Num", 0))
	if n == 0:
		return
	var h := "_Hint" + _h2(n)
	if hints_recorder.has(h + "_Dialogue"):
		return
	hints_recorder["_Found_Hint_Num"] = \
		str(hints_recorder.get("_Found_Hint_Num", "")) + _h2(n)
	var d := shown_dialogue.replace("<", " ").replace(">", " ")
	hints_recorder[h + "_Dialogue"] = d
	var item := str(rd("_Rando_Hint" + _h2(n) + "_Item", "UNDEFINED"))
	hints_recorder[h + "_Item"] = item
	var word := RandoGen.gml_string_letters(item)
	var pos := d.find(word)
	hints_recorder[h + "_Text01"] = d.substr(0, pos) if pos > 0 else ""
	var tail_i := pos + word.length() if pos >= 0 else word.length()
	hints_recorder[h + "_Text02"] = \
		d.substr(tail_i) if d.length() > tail_i else ""

## Per-room-start `_Hint<i>_Item_Found` recompute (g_Room_Start:1041-1062):
## spells check f.spells & bit, everything else item_acquired.
static func refresh_hints_found() -> void:
	if not npc_hints_active():
		return
	var count := int(rd("_Rando_Hint_Count", 0))
	for i in range(1, count + 1):
		var item = rd("_Rando_Hint" + _h2(i) + "_Item")
		if item == null:
			continue
		var found := 0
		if SPELL_BITS.has(str(item)):
			found = Player.spells_learned & int(SPELL_BITS[str(item)])
		else:
			found = 1 if item_acquired(str(item)) else 0
		hints_recorder["_Hint" + _h2(i) + "_Item_Found"] = found

## NPC_init2.gml:166-184: a sign of a town that sits at another town's place. Its
## `_Town_Sign_Dialogue_Datakey<town>` row is never written (`if (0)`,
## Rando_randomize_town_locations.gml), so only Old Kasuto's sign changes, to
## `_Old_KasutoB` = 00_13_ (init_data_dialogue.gml).
static func sign_dialogue(dk: String, town: String, room: String) -> String:
	if dk == "00_07_" and town != "" and SaveGame.setting("_Randomize_Town_Locations") != 0 \
			and str(rd("_Town_Rando" + town + "A", town)) != town \
			and not (RandoGen.town_db().get("landlocked", []) as Array).has(room):
		return "00_13_"
	return dk


## item_acquired.gml: f.items & the registry bit for the item TYPE, and the
## dolls by their id. Containers/keys/pbags never appear in the hint-item list.
static func item_acquired(item_id: String) -> bool:
	if item_id.begins_with("_1UP"):                            # :46-49
		return SaveGame.doll_acquired(item_id)
	var reg: Dictionary = ItemPickup.registry()
	for obj in reg:
		var e: Dictionary = reg[obj]
		if str(e.get("type", "")) == item_id and e.get("bit") != null:
			return (Player.items & int(e.bit)) != 0
	return false

## Rows for the pause hold-B found-hints view (draw_rando_hints.gml):
## [text01, item_word, text02, found] per found hint, in found order.
static func found_hint_rows() -> Array:
	var rows: Array = []
	var nums := str(hints_recorder.get("_Found_Hint_Num", ""))
	for i in range(0, nums.length() - 1, 2):
		var h := "_Hint" + nums.substr(i, 2)
		if not hints_recorder.has(h + "_Item"):
			continue
		rows.append([
			str(hints_recorder.get(h + "_Text01", "UNDEFINED")),
			RandoGen.gml_string_letters(
				str(hints_recorder.get(h + "_Item", "UNDEFINED"))),
			str(hints_recorder.get(h + "_Text02", "UNDEFINED")),
			int(hints_recorder.get(h + "_Item_Found", 0)) != 0,
		])
	return rows

## Per-dungeon key total for the hold-Y keys view: the generator writes
## `_Dungeon<NN>_Key_Count` overlay rows (port-only rows; equals GM's
## data-load census dm_spawn values).
static func dungeon_key_total(dungeon: int) -> int:
	return int(rd("_Dungeon" + _h2(dungeon) + "_Key_Count", 0))


# ---------------------------------------------------------- R4f palettes
## g.RandoPalette_state: 0 off, 1 Link and the dungeons, 2 every scene.
static func palette_state() -> int:
	return state("palette")


## A room start or a new skin: p_Room_Start_palette_rando.gml:101-121 and
## get_pc_skin_palette.gml:39 read the state for Link's colours.
static func take_pc_palette() -> void:
	pc_palette = palette_state()


## The pal_table splice (p_Room_Start_palette_rando.gml): dungeon areas get
## the generated BGR1/BGR2 columns + the derived dark BGR4 "B"-slot + the
## FGWALL->BGWALL/WINDOW shade pass; non-dungeon scenes re-roll the
## generator-chosen column. Mutates `table` in place (Palette.scene_table
## columns; 0 = PI_BGR1). Called by scene_loader before materials build.
## `room` = _scene_used (:20); its row is a whole palette in GM (:28), so the
## columns that were not rolled come from the row's own file. `dungeon`: g.dungeon_num
## of the room itself (:17), which state 1 and the wall shades ask for.
static func apply_palette_rando(table: Array, tile: String, j: Dictionary,
		room := "", file := "", dungeon := tile.begins_with("Palc")) -> void:
	var st := palette_state()
	if table.is_empty() or not (st == 2 or (st and dungeon)):
		return
	var area := "_%s_" % tile.substr(0, 5)
	var rrow = rd("_Palette_Rando" + room) if room != "" else null
	if rrow is Dictionary:
		var from := str(rrow.get("tile", file))
		if from != file:
			var own := Palette.scene_table(SceneLoader.load_json(SceneLoader.scene_json_path(from)))
			for i in mini(table.size(), own.size()):
				table[i] = own[i]
		area = str(rrow.get("area", area))
	var arow = rd("_Palette_RandoArea" + area)
	if arow is Dictionary:
		_set_col(table, 0, arow.get("bgr1", []))
		_set_col(table, 1, arow.get("bgr2", []))
		if table.size() > 3:
			table[3][2] = Color(str(arow.get("bgr4_b", "#010101")))
		if dungeon:
			_wall_shade_pass(table, j)
		return
	# a file made before the rows were kept by room has them by tile
	var srow = rrow if rrow is Dictionary else rd("_Palette_Rando" + tile)
	if srow is Dictionary:
		var col := clampi(int(srow.get("col", 0)), 0, table.size() - 1)
		_set_col(table, col, srow.get("pal", []))

static func _set_col(table: Array, col: int, pal: Array) -> void:
	if col >= table.size() or pal.size() < 8:
		return
	var out := []
	for c in pal:
		out.append(Color(str(c)))
	table[col] = out

## p_Room_Start_palette_rando:17-66: FGWALL01_01's PI shade x0.8-value ->
## every BGWALL01_01/WINDOW01 layer PI's shade slot (key-colour hits ->
## C_BLK1).
static func _wall_shade_pass(table: Array, j: Dictionary) -> void:
	var ver := Palette.data_system_ver(j)
	var fg_pi := 0
	for L in j.get("layers", []):
		var n := str(L.get("name", ""))
		if n.contains("FGWALL01_01"):
			fg_pi = int(Palette.layer_palette(n, ver).pi)
			break
	if fg_pi >= table.size():
		return
	var shd: Color = table[fg_pi][2]
	var hsv := RandoGen._hsv_of("#%02X%02X%02X" % [shd.r8, shd.g8, shd.b8])
	var dim := RandoGen._make_hsv(int(hsv[0]), int(hsv[1]),
		maxi(0, int(floorf(int(hsv[2]) * 0.8))))
	var dimmed := Color(RandoGen._snap_key(dim, null))
	for L in j.get("layers", []):
		var n := str(L.get("name", ""))
		if n.contains("BGWALL01_01") or n.contains("WINDOW01"):
			var pi := int(Palette.layer_palette(n, ver).pi)
			if pi < table.size():
				table[pi][2] = dimmed

## The PC/cucco tunic tier for the player's palette hook. Returns the
## [c0, c1, c2] tier row or [] (row absent / gate off).
static func pc_tunic_tier(row_key: String, tier: int) -> Array:
	if not (palette_state() if pc_palette < 0 else pc_palette):
		return []
	var row = rd(row_key)
	if row is Dictionary:
		var tiers: Array = row.get("tiers", [])
		if tier < tiers.size() and tiers[tier] is Array:
			return tiers[tier]
	return []


## g_Room_Start_1a:73-74/:93-94: objver = object NAME + 2-hex version.
## Returns [name, ver] or [] when the tail isn't 2 hex digits.
static func split_objver(objver: String) -> Array:
	if objver.length() < 3:
		return []
	var tail := objver.substr(objver.length() - 2, 2).to_upper()
	for ch in tail:
		if not ("0123456789ABCDEF".contains(ch)):
			return []
	return [objver.substr(0, objver.length() - 2), ("0x" + tail).hex_to_int()]
