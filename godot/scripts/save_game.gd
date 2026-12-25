class_name SaveGame
## JSON save with a 3-slot axis (W4 title lane): user://save_1..3.json mirror
## GM's SaveFile_1..3.txt (SAVE_FILE_MAX = 3, ZALiA.project.gmx macro;
## f_init.gml:28-34). Player stats/items, current scene, and a per-scene
## "consumed" set (collected pickups / opened doors) so they stay gone on
## revisit. (The GM game uses an encoded per-key format; not replicated.)
##
## MIGRATION (plan Phase H decision, W4): a pre-slot user://save.json is
## copied into slot 1 on first ensure_slots() with save_created=1 and
## save_name "LINK" space-padded to 8 (SAVE_NAME_CHAR_LIMIT = 8). The old
## file is left in place as a backup; it is never read again.

## Base dir for the slot files. Probes point this at a sandbox dir so slot
## tests never touch the player's real saves.
static var dir := "user://"

## The active slot (GM f.file_num). FileSelect sets it; F5/F9 and every
## autosave path write through it.
static var current_slot := 1

## Slot-card fields (GM f.save_name / f.quest_num — FS_set_stats.gml reads
## them straight from the file for the slot cards).
static var save_name := "        "   # 8 chars, space-padded (SAVE_NAME_EMPTY)
## GM f.quest_num (clamped 1..2 on load, file_load.gml:22). GAMEPLAY-LIVE
## since task #198: spawn gating, tile-file pick, boss buffs, Zelda ver and
## the defeated/fought datakeys all read it. Entry paths: the "ZELDA"
## REGISTER name (FileSelect_register_file.gml:25-28) and the credits-Pause
## New Game+ (quest2_rollover below).
static var quest_num := 1
static var cont_town := 0            # f.cont_run_town_num / "_Save_Town_Num": the save house used last

## RANDO per-file settings + seeds (task #203 R4a). GM keeps the FileSelect
## rando settings snapshot as a `_Save_File_Settings` JSON INSIDE the slot
## save (FileSelect_register_file writes it; file_load.gml:66-77 loads it
## into global.dm_save_file_settings) and the per-quest seeds as saved
## values `_File_Seed_Quest<N>` (FileSelect_change_rando_seed:24-25).
## The R4 load-applies and the enemy-swap method gate read THESE — the R1
## row-presence deviation is retired (DEFERRED "apply gates" row).
static var file_settings := {}       # GM `_Randomize_*` / `_File_Start_*` keys
static var file_seeds := {}          # quest (1/2) -> 32-bit seed


## GM idiom val(ds_map_find_value(global.dm_save_file_settings, key)) —
## a missing key reads as 0.
static func setting(key: String, def := 0) -> int:
	return int(file_settings.get(key, def))


## OptionsMenu_RandoOptions_update.gml:177-200: a setting of the running file, put into its
## slot at once and alone (set_saved_value). False: it stays in this session.
static func set_file_setting(key: String, v: int) -> bool:
	file_settings[key] = v
	var data := read_json(slot_path(current_slot))
	if data.is_empty():
		return false
	data["file_settings"] = file_settings
	return write_text(slot_path(current_slot), JSON.stringify(data))


# ------------------------------------------------- files that survive a cut
## Every save and randomizer file goes to the disk here, and the preferences through _write;
## false = not written (the player is told) and the old file is as it was. The new text goes
## to <path>.tmp and is read back, the old file becomes <path>.bak, then .tmp gets the real
## name. DirAccess removes a file before it renames another over it, so for a moment there may
## be none of that name: read_json then takes .tmp. `fresh`: a game that begins or is erased. It leaves no .bak, so
## nothing can fall back to the game that was there. `plain`: no JSON (the spoiler).
static func write_text(path: String, text: String, fresh := false, plain := false) -> bool:
	if _write(path, text.to_utf8_buffer(), fresh, plain):
		return true
	_failed("%s could not be written" % path)
	return false


static func _failed(why: String) -> void:
	push_error(why)
	SaveNotice.open()


static func _write(path: String, bytes: PackedByteArray, fresh: bool, plain: bool) -> bool:
	# renaming would get around a write protection
	if DirAccess.dir_exists_absolute(path) or (FileAccess.file_exists(path)
			and FileAccess.open(path, FileAccess.READ_WRITE) == null):
		return false
	_finish_write(path)
	var tmp := path + ".tmp"
	var bak := path + ".bak"
	var whole := _parse(path) != null
	if not _put(tmp, bytes) or not (whole or plain or _keep_damaged(path)) \
			or (fresh and not _remove(bak)):
		_remove(tmp)
		return false
	if whole and not fresh:                    # an unreadable file must not replace a good .bak
		DirAccess.rename_absolute(path, bak)
	# A file that another program is reading cannot be renamed, only written. While that lasts
	# .tmp holds the whole text.
	if DirAccess.rename_absolute(tmp, path) == OK or _put(path, bytes):
		_remove(tmp)
		return true
	if whole and not FileAccess.file_exists(path):
		DirAccess.rename_absolute(bak, path)
	if _parse(path) != null:
		_remove(tmp)
	return false


static func _put(path: String, bytes: PackedByteArray) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	var ok := f.store_buffer(bytes) and f.get_error() == OK
	f.close()
	return ok and FileAccess.get_file_as_bytes(path) == bytes


static func _remove(path: String) -> bool:
	return not FileAccess.file_exists(path) or DirAccess.remove_absolute(path) == OK


## A write that was cut short: its .tmp gets the real name when the old file was gone by then,
## and is dropped when the old file is still there.
static func _finish_write(path: String) -> void:
	var tmp := path + ".tmp"
	if not FileAccess.file_exists(tmp):
		return
	if _parse(path) != null:
		_remove(tmp)
	elif _parse(tmp) != null and _keep_damaged(path):
		DirAccess.rename_absolute(tmp, path)


## The Dictionary in a JSON file, null when there is none.
static func _parse(path: String) -> Variant:
	return parse_dict(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null


## The Dictionary in a JSON text, null for anything else (JSON.parse_string reports an error).
static func parse_dict(text: String) -> Variant:
	var j := JSON.new()
	return j.data if j.parse(text) == OK and j.data is Dictionary else null


## What `path` holds, {} for nothing. An unreadable file, or one that is missing beside a .tmp
## (a write was cut short), is replaced by .tmp or else .bak. A file that is missing without
## that sign was taken away by the player: it stays away.
static func read_json(path: String) -> Dictionary:
	var data = _parse(path)
	if data == null and path in [slot_path(1), slot_path(2), slot_path(3)] \
			and FileAccess.file_exists(path) and FileAccess.open(path, FileAccess.READ) == null:
		return {}                    # another program holds this game: its .bak is an older one
	if data == null and (FileAccess.file_exists(path) or FileAccess.file_exists(path + ".tmp")):
		data = _parse(path + ".tmp")
		if data == null:
			data = _parse(path + ".bak")
	return data if data is Dictionary else {}


## A copy of a file nobody can read, before something else takes its place: save_1.damaged,
## then .damaged2 and so on, never over an older one. False = no copy could be made.
static func _keep_damaged(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return true
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var bytes := f.get_buffer(f.get_length())
	f.close()
	if bytes.is_empty():
		return true
	var to := path.get_basename() + ".damaged"
	var n := 1
	while FileAccess.file_exists(to):
		if FileAccess.get_file_as_bytes(to) == bytes:
			return true
		n += 1
		to = path.get_basename() + ".damaged%d" % n
	if not _put(to, bytes):
		_remove(to)
		return false
	print("KEPT the unreadable ", path, " as ", to)
	return true


## Before slot n gets a new game or none: a file that is no game for the port, but may be one
## for its owner, is kept with its randomizer files. An erased slot has two keys.
static func _keep_lost_game(n: int) -> bool:
	var path := slot_path(n)
	if not FileAccess.file_exists(path):
		return true
	var data = _parse(path)
	if data != null and (data.size() <= 2 or read_slot_card(n).created):
		return true
	for p in [path, path + ".bak"] + _rando_files(n):
		if not _keep_damaged(p):
			_failed("%s could not be copied" % p)
			return false
	return true


static func _rando_files(n: int) -> Array:
	return [RandoData.sidecar_path(n), RandoData.tileset_path(n), RandoGen.spoiler_path(n)]


const SAVE_NAME_CHAR_LIMIT := 8      # ZALiA.project.gmx macro
const SAVE_NAME_EMPTY := "        "  # string_repeat(" ", 8)


static func slot_path(n: int) -> String:
	return dir + "save_%d.json" % clampi(n, 1, 3)


## One-time migration + GM "files always exist" shape (init_save_files.gml
## stamps eliminated defaults at boot; the port keeps missing-file == the
## eliminated shape, so only the legacy copy needs doing).
static func ensure_slots() -> void:
	for n in [1, 2, 3]:
		_finish_write(slot_path(n))
	if FileAccess.file_exists(slot_path(1)) or not read_json(slot_path(1)).is_empty():
		return
	var data := read_json(dir + "save.json")
	if data.is_empty():
		return
	data["save_created"] = 1
	data["save_name"] = "LINK    "        # migration name (user decision)
	data["quest_num"] = 1
	if write_text(slot_path(1), JSON.stringify(data), true):
		print("MIGRATED user://save.json -> save_1.json (name LINK)")


## Light card read for the FileSelect slot rows (GM FS_set_stats.gml:22-28:
## save_created / quest_num / death_count / level_atk / level_mag / level_lif
## [+ crystals, fetched but never drawn — FileSelect_Draw has no col-6 read]).
## Does NOT hydrate Player statics. A missing/eliminated file reads as the
## eliminated shape (created 0, blank name). `damaged`: there is a file, but neither it nor
## its .bak can be read (the port never writes an empty one).
static func read_slot_card(n: int) -> Dictionary:
	ensure_slots()
	var card := {"created": false, "damaged": false, "name": SAVE_NAME_EMPTY, "quest": 1,
		"deaths": 0, "atk": 1, "mag": 1, "lif": 1}
	var data := read_json(slot_path(n))
	if data.is_empty():
		card.damaged = FileAccess.file_exists(slot_path(n)) and _parse(slot_path(n)) == null
		return card
	card.created = _num(data.get("save_created")) != 0
	card.name = _text(data.get("save_name"), SAVE_NAME_EMPTY)
	card.quest = _num(data.get("quest_num"), 1)
	card.deaths = _num(data.get("deaths"))
	card.atk = _num(data.get("atk"), 1)
	card.mag = _num(data.get("mag"), 1)
	card.lif = _num(data.get("lif"), 1)
	# the file card's rando info (refresh_save_file_rando_info census: any
	# `_Randomize_*` key on) + the quest-1 seed for Rando_draw_seed
	card.rando = false
	card.seed = 0
	var fsett := numbers(data.get("file_settings"))
	for k in fsett:
		if k.begins_with("_Randomize") and fsett[k] != 0:
			card.rando = true
			break
	card.seed = numbers(data.get("file_seeds")).get("1", 0)
	return card


# What a field of a save file holds. A value of another type counts as missing. JSON brings
# every number as a float.
static func _is_num(v) -> bool:
	return v is int or v is bool or (v is float and absf(v) < 9.0e18)


static func _num(v, def := 0) -> int:
	return int(v) if _is_num(v) else def


static func _text(v, def := "") -> String:
	return v if v is String else def


static func _map(v) -> Dictionary:
	return v if v is Dictionary else {}


static func _list(v) -> Array:
	return v if v is Array else []


## A map of whole numbers: entries of another type are left out.
static func numbers(v) -> Dictionary:
	var out := {}
	for k in _map(v):
		if _is_num(v[k]):
			out[str(k)] = int(v[k])
	return out


## A set: "<key>" -> true.
static func _flags(v) -> Dictionary:
	var out := {}
	for k in _map(v):
		if _num(v[k]) != 0:
			out[str(k)] = true
	return out


## The slot file's persisted per-quest seeds (`_File_Seed_Quest<N>`,
## FileSelect_change_rando_seed:24-25) — PRESENT keys only, so the
## FileSelect dm_RandoSeeds hydration (Create:257-275 / Room_Start:49-67)
## can tell a missing seed from a saved 0 (#217 audit F1).
static func slot_seeds(n: int) -> Dictionary:
	var fsd := numbers(read_json(slot_path(n)).get("file_seeds"))
	var out := {}
	for q in [1, 2]:
		if fsd.has(str(q)):
			out[q] = fsd[str(q)]
	return out


## Register a fresh file into slot n (GM FileSelect_register_file ->
## init_new_save_file -> set_save_props_def.gml: quest per the ZELDA seam,
## death_count 0, lives STARTING_LIVES 3, levels 1/1/1, xp 0, spells 0,
## skills 0, items 0, reen = "_WestA_0000" -> the port's scene "" = the
## North-Palace start).
## `whole`: all of FileSelect_register_file, with the start items of a rando file and the
## world. The slot is written last, so a file that counts as made has its world.
static func register_slot(n: int, name8: String, quest := 1,
		settings := {}, seeds := {}, whole := false) -> bool:
	ensure_slots()
	# an empty slot may still hold the rando files of a game that an older version of
	# the port erased (file_save.gml:12-48 empties them for a missing file too)
	if not read_slot_card(n).created:
		if not _keep_lost_game(n):
			return false
		if not _clear_rando_files(n):
			SaveNotice.open()
			return false
	var data := _new_file(name8, quest, settings, seeds)
	if whole:
		if can_use_start_selections(settings):
			_start_handicaps(data, settings)
		if not RandoGen.generate_for_slot(n, int(seeds[1]), [quest], settings, false):
			return false
	return write_text(slot_path(n), JSON.stringify(data), true)


static func _new_file(name8: String, quest: int, settings: Dictionary, seeds: Dictionary) -> Dictionary:
	var data := {
		"save_created": 1, "save_name": name8, "quest_num": quest,
		"deaths": 0,
		"scene": "", "save_town": 0,       # a new file starts at the North Palace
		# GM 32-scale: CONT_MIN(3) containers = 9 pieces = 96 HP/MP (f_init.gml)
		"hp": 96, "mp": 96, "hp_max": 96, "mp_max": 96,
		"cont_pieces_hp": 9, "cont_pieces_mp": 9,
		"lives": 3,                        # g.STARTING_LIVES (g_Create.gml:3061)
		"xp": 0, "items": 0, "spells": 0, "skills": 0,
		"atk": 1, "mag": 1, "lif": 1,      # level_atk/mag/lif = 1
		"palaces": 0, "keys": {},
		"ver": SAVE_VERSION,
	}
	Balance.new_file(data)
	# GM FileSelect_register_file writes the settings snapshot + both quests'
	# seeds into the fresh file (`_Save_File_Settings` + `_File_Seed_Quest<N>`)
	if not settings.is_empty():
		data["file_settings"] = settings
	if not seeds.is_empty():
		data["file_seeds"] = seeds
	return data


## Start-handicap application (FileSelect_register_file.gml:52-137, task
## #203 R6a — rando-on files only): start levels, item bits, container
## pieces (count x 3, get_stat_max = count x 32), spell/skill bits, and
## the LIFE DOLLS: the first N doll ids are `_Acquired` (:158-176), so those
## dolls are gone from the world and count towards the lives of every run.
static func apply_start_handicaps(n: int, setts: Dictionary) -> bool:
	var data := read_json(slot_path(n))
	if data.is_empty():
		return false
	_start_handicaps(data, setts)
	return write_text(slot_path(n), JSON.stringify(data))


static func _start_handicaps(data: Dictionary, setts: Dictionary) -> void:
	data["atk"] = clampi(int(setts.get("_File_Start_Level_Attack", 1)), 1, 9)
	data["mag"] = clampi(int(setts.get("_File_Start_Level_Magic", 1)), 1, 9)
	data["lif"] = clampi(int(setts.get("_File_Start_Level_Life", 1)), 1, 9)
	data["items"] = int(data.get("items", 0)) | int(setts.get("_File_Start_Items", 0))
	var chp := clampi(int(setts.get("_File_Start_Container_HP", 3)), 1, 9)
	var cmp := clampi(int(setts.get("_File_Start_Container_MP", 3)), 1, 9)
	data["cont_pieces_hp"] = chp * 3
	data["cont_pieces_mp"] = cmp * 3
	data["hp_max"] = chp * 32
	data["mp_max"] = cmp * 32
	data["hp"] = chp * 32
	data["mp"] = cmp * 32
	var spells := int(data.get("spells", 0))
	var bit := 1
	for k in ["_File_Start_PROTECT", "_File_Start_JUMP", "_File_Start_HEAL",
			"_File_Start_FAIRY", "_File_Start_FIRE", "_File_Start_REFLECT",
			"_File_Start_ENIGMA", "_File_Start_THUNDER"]:
		if int(setts.get(k, 0)) != 0:
			spells |= bit
		bit <<= 1
	data["spells"] = spells
	var skills := int(data.get("skills", 0))
	if int(setts.get("_File_Start_STABDOWN", 0)) != 0:
		skills |= 1
	if int(setts.get("_File_Start_STABUP", 0)) != 0:
		skills |= 2
	data["skills"] = skills
	data["dolls"] = _start_dolls(setts, DOLL_COUNT - int(int(data.get("quest_num", 1)) == 2))
	data["start_dolls"] = data["dolls"]


## `_CanUseStartWithSelections`: written at the registration when one of these 18 settings is
## on (FileSelect_register_file.gml:12-54). _Randomize_Enemy_Difficulty is not one of them.
static func can_use_start_selections(setts: Dictionary) -> bool:
	for k in ["_Randomize_Palette", "_Randomize_Dungeon_Tileset_",
			"_Randomize_Item_Locations", "_Randomize_PBAG_Locations",
			"_Randomize_Skill_Locations", "_Randomize_Spell_Locations",
			"_Randomize_Spell_Cost", "_Randomize_Enemy_Method",
			"_Randomize_Enemy_Spawner", "_Randomize_Enemy_ENIGMA",
			"_Randomize_Enemy_HP", "_Randomize_Enemy_Damage",
			"_Randomize_Dungeon_Room", "_Randomize_Dungeon_Locations",
			"_Randomize_Dungeon_Boss", "_Randomize_Town_Locations",
			"_Randomize_Level_Cost", "_Randomize_XP"]:
		if int(setts.get(k, 0)) != 0:
			return true
	return false


## Whether the file is played in a world of its own (the 18, and the port's own two).
static func needs_world() -> bool:
	return can_use_start_selections(file_settings) or setting("_Randomize_Scene") != 0 \
		or setting("_Randomize_Overworld_Biome") != 0


## The start items, containers and dolls again, on the new quest-2 file
## (Cutscene_GameEnd_1B_update.gml:865-914). Containers only from the three a file
## has on up; all the dolls asked for, without the register's quest-2 clamp.
static func apply_quest2_start(n: int, setts: Dictionary) -> bool:
	var data := read_json(slot_path(n))
	if data.is_empty():
		return false
	_quest2_start(data, setts)
	return write_text(slot_path(n), JSON.stringify(data))


## In Hard there are no lives to start with: the dolls stay where they are, with what they give there.
static func _start_dolls(setts: Dictionary, most: int) -> int:
	return 0 if int(setts.get(HardMode.SETTING, 0)) == 1 else clampi(int(setts.get("_File_Start_Dolls", 0)), 0, most)


static func _quest2_start(data: Dictionary, setts: Dictionary) -> void:
	data["items"] = int(data.get("items", 0)) | int(setts.get("_File_Start_Items", 0))
	for k in ["hp", "mp"]:
		var c := int(setts.get("_File_Start_Container_" + k.to_upper(), 0))
		if c >= int(data["cont_pieces_" + k]) / 3:
			data["cont_pieces_" + k] = c * 3
			data[k + "_max"] = c * 32
			data[k] = c * 32
	data["dolls"] = _start_dolls(setts, DOLL_COUNT)
	data["start_dolls"] = data["dolls"]


## Eliminate slot n (GM Eliminate_update: blank the name then file_save(n,
## true) — file_save.gml's eliminate arm rewrites the file as the
## {save_created: 0, save_name: 8 spaces} empty card; files always exist).
## The slot goes first: a game must not lose its world without being erased.
static func eliminate_slot(n: int) -> bool:
	if not _keep_lost_game(n) or not write_text(slot_path(n), JSON.stringify(
			{"save_created": 0, "save_name": SAVE_NAME_EMPTY}), true):
		return false
	_clear_rando_files(n)          # what is left is not read and goes with the next new game
	return true


## file_save.gml:22-47: the rando files of an erased slot go with it, and with them the
## found hints (`_Found_Hint` in the data file).
static func _clear_rando_files(n: int) -> bool:
	RandoData.hints_recorder.clear()
	for p in _rando_files(n):
		if not (_remove(p + ".tmp") and _remove(p + ".bak") and _remove(p)):
			push_error("%s could not be removed" % p)
			return false
	return true


## QUEST 2 New Game+ (Cutscene_GameEnd_1B_update.gml:442-476): at the
## end-of-credits tableau, Pause re-inits the SAME slot as quest 2
## (init_new_save_file(file, 2) = the full set_save_props_def reset +
## quest_num = 2 + `_Quest_Started` cleared + `_Quest02_Duration = 0`) and
## carries over seven fields: skills, spells, level_atk/mag/lif,
## Cucco_skills, CuccoSpell2_Acquired (:444-452 snapshot, :455-474 restore).
## The XP last SAVED stays too: file_save.gml:49-86 writes into the map the file
## already holds, and "_XP" is not one of the keys it writes.
## Items/containers/keys and every progress map reset with the file. GM's
## `game_completed_count++` (:453) runs BEFORE the reset and is always wiped
## (net 0) — the port tracks no such counter, nothing owed.
## The slot is written once, with all that is carried over, and after the world: whenever the
## program ends, the file is the finished quest 1 or the whole quest 2. False: not written, and
## the run is what it was.
static func quest2_rollover() -> bool:
	var before := _run_data("", Player.xp)
	var hints := RandoData.hints_recorder.duplicate()
	var skills := Player.skills
	var spells := Player.spells_learned
	var atk := Player.atk_level
	var mag := Player.level_mag
	var lif := Player.level_lif
	var cucco := Player.cucco_skills
	var cucco2 := Player.cucco2_acquired
	var saved_xp := _num(read_json(slot_path(current_slot)).get("xp"))
	var q1_dur := quest_duration       # GM keeps `_Quest01_Duration` dormant (#205 S6)
	# Cutscene_GameEnd_1B_update.gml:556-560 (task #203 R6a): with rando on,
	# the quest-2 overlay REGENERATES at the rollover from the file's stored
	# seed relation + settings snapshot (before the reload below reads it).
	var rando_on := false
	for k in file_settings:
		if str(k).begins_with("_Randomize") and int(file_settings[k]) != 0:
			rando_on = true
			break
	if rando_on and file_seeds.has(1) and not RandoGen.generate_for_slot(
			current_slot, int(file_seeds[1]), [2], file_settings):
		return false
	# GM re-inits the SAME slot: `_Save_File_Settings`/seeds survive in the
	# file (1B's rando arm re-reads them for the quest-2 regen, :487-560)
	var data := _new_file(save_name, 2, file_settings, file_seeds)   # init_new_save_file(file, 2)
	if can_use_start_selections(file_settings):
		_quest2_start(data, file_settings)
	_hydrate(data)   # statics from the fresh file = the live reset
	Player.skills = skills
	Player.spells_learned = spells
	Player.atk_level = atk
	Player.level_mag = mag
	Player.level_lif = lif
	Player.cucco_skills = cucco
	Player.cucco2_acquired = cucco2
	Player.xp = saved_xp                        # file_load.gml:50
	Player.recompute_xp_next_on_load()
	quest_num = 2
	quest_duration = 0                          # _Quest02_Duration = 0
	quest_dur_q1 = q1_dur                       # dormant q1 key survives (#205 S6)
	# persist the carry (GM set_saved_value, :459-474)
	if not write_text(slot_path(current_slot), JSON.stringify(_run_data("", Player.xp)), true):
		_hydrate(before)
		RandoData.hints_recorder = hints
		return false
	# GameEnd_1B_update.gml:486-506 (#205 S4): the rollover clears the found-hint recorder and
	# scrubs `_Found_Hint` out of the rando sidecar. Last, so that quest 1 keeps its hints
	# until quest 2 is on the disk.
	RandoData.hints_recorder.clear()
	RandoData.full.erase("_Found_Hint")
	var world := read_json(RandoData.sidecar_path(current_slot))
	if world.erase("_Found_Hint"):
		write_text(RandoData.sidecar_path(current_slot), JSON.stringify(world), true)
	return true


## Save schema version. v2 re-keyed the per-spawn `consumed`/`explored` maps from
## the TILE file to the ROOM id (shared-tile spawns fix). A pre-v2 save's maps are
## keyed the old way and would mis-resolve, so load_save() drops them on an older
## version (scalar progress — hp/xp/items/keys/spells/levels — is kept; you re-collect
## already-grabbed pickups + re-reveal map pages once).
const SAVE_VERSION := 2

## scene -> array of consumed spawn indices
static var consumed := {}
## Link dolls found (get_life_doll_count.gml: the _Acquired ids of f.dm_1up_doll)
static var dolls := 0
const DOLL_COUNT := 4            # f.dm_1up_doll[?STR_Count]
## How many of them the file started with: _1UP01 up to this number are taken.
static var start_dolls := 0


## 1up_data of SceneData01: the four dolls by spawn datakey.
const DOLL_SPAWNS := {"_DthMt_22_PRIO00": "_1UP01", "_MazIs_A_PRIO00": "_1UP02",
	"_PalcB_16_PRIO01": "_1UP03", "_PalcG_29_PRIO04": "_1UP04"}


## f.dm_1up_doll[?item_id+STR_Acquired]: the file started with it, or Link took it where
## it is (the randomizer's place for it, else its own unless something else lies there).
static func doll_acquired(item_id: String) -> bool:
	if start_doll(item_id):
		return true
	var dk := str(RandoData.item_spawn_dk.get(item_id, ""))
	if dk == "":
		dk = str(DOLL_SPAWNS.find_key(item_id))
		if RandoData.spawn_item_override.has(dk):
			return false
	return spawn_taken(dk)


## Whether the item of a spawn datakey (room + "_" + trigger + 2 hex digits) was taken.
static func spawn_taken(dk: String) -> bool:
	var at := dk.rfind("_")
	var room := dk.substr(0, maxi(at, 0))
	if not consumed.has(room):
		return false
	var trig := dk.substr(at + 1, dk.length() - at - 3)
	var left := dk.right(2).hex_to_int()
	var rows := _spawn_rows(SceneLoader.load_json("res://data/spawns.json"), room)
	for i in rows.size():
		if str(rows[i].get("trigger", "")) == trig:
			if left == 0:
				return is_consumed(room, i + 1)
			left -= 1
	return false


## A room's spawn rows, as main.gd's populate counts them (from 1).
static func _spawn_rows(db: Dictionary, room: String) -> Array:
	var r: Dictionary = db.get("rooms", {}).get(room, {})
	return r.spawns if r.has("spawns") else \
		db.get("tiles", {}).get(str(r.get("tile", room)), {}).get("spawns", [])


## `item_id` = "_1UP" + 2 hex digits, as in f.dm_1up_doll.
static func start_doll(item_id: String) -> bool:
	return item_id != "" and item_id.trim_prefix("_1UP").hex_to_int() <= start_dolls


## "<scene>_p<page>" -> true — explored map pages (GM f.dm_explored,
## update_explored_data; feeds the pause-map dungeon branch).
static var explored := {}

## Pushable block positions (GM f.dm_quests <dk>_XL/_YT): "<scene>:<idx>" ->
## Vector2i. Persists where you left a pushed block within the session/save.
static var pushables := {}
## <dk>_Rm: the room of a block that fell out of its own ("<scene>:<idx>" -> room).
static var pushable_rooms := {}


static func save_pushable(scene: String, idx: int, xl: int, yt: int, room := "") -> void:
	var k := "%s:%d" % [scene, idx]
	pushables[k] = Vector2i(xl, yt)
	if room != "":
		pushable_rooms[k] = room


## The room a block is in now.
static func pushable_room(scene: String, idx: int) -> String:
	return str(pushable_rooms.get("%s:%d" % [scene, idx], scene))


static func get_pushable(scene: String, idx: int):
	return pushables.get("%s:%d" % [scene, idx], null)


static func reset_pushable(scene: String, idx: int) -> void:
	pushables.erase("%s:%d" % [scene, idx])
	pushable_rooms.erase("%s:%d" % [scene, idx])


## Permanently-defeated Kakusu (GM f.dm_kakusu): "<scene>:<idx>" keys, plus a
## running "_Defeated_Count" (get_kakusu_count feeds the Maze-Island Moai).
static var kakusu := {}


static func kakusu_defeated(scene: String, idx: int) -> bool:
	return kakusu.has("%s:%d" % [scene, idx])


## `look`: its slime on the Moai's ground (0 slime, 1 slime with one eye, 2 the clear one).
static func defeat_kakusu(scene: String, idx: int, look := 2) -> void:
	var key := "%s:%d" % [scene, idx]
	if kakusu.has(key):
		return
	kakusu[key] = true
	kakusu["_Defeated_Count"] = int(kakusu.get("_Defeated_Count", 0)) + 1
	kakusu[GameObj.hex_str(kakusu["_Defeated_Count"]) + "_Sprite_Type"] = look


static func kakusu_count() -> int:
	return int(kakusu.get("_Defeated_Count", 0))


## NPC_C spell-sequence tablets (GM generate_spell_sequences.gml, stored in
## f.dm_quests). GM builds the required sequence for each of the 3 tablets
## PROCEDURALLY at new-game (FileSelect_Step:195 count=4 non-rando) — there is no
## static sequence to extract. We mirror the GM GENERATION MODEL exactly (seeds
## 32/64/64, the three shuffled group tables, difficulty-count gating), generate
## it ONCE per save at the file start (file_start_puzzles), and persist it so
## it stays stable. DETERMINISM: ds_list_shuffle draws on GM's engine stream,
## which a non-rando file start seeds with randomize() (FileSelect_Step:115-118)
## -- NOT reproducible run-to-run even in GM. The port draws on GmEngineRng
## (the engine stream, not the NES-LFSR GmRandom). Within a save the sequences
## are fixed once generated.
static var spell_sequences := {}       # tablet index (0/1/2) -> Array[int] spell bits
static var spell_seq_done := {}         # "<scene>:<idx>" -> true (dk_spawn+"_Complete")
static var spell_hylian := {}           # tablet index -> Array[String] lorem words

## g.dl_LOREM (g_Create.gml:260-314), all 54 rows, order verbatim.
const LOREM := ["LOREM", "IPSUM", "DOLOR", "SIT", "AMET", "CONSECTETU",
	"ADIPISCING", "ELIT", "SED", "EIUSMOD", "TEMPOR", "INCIDIDUNT", "LABORE",
	"DOLORE", "MAGNA", "ALIQUA", "ENIM", "MINIM", "VENIAM", "QUIS", "NOSTRUD",
	"EXERCITATI", "ULLAMCO", "LABORIS", "NISI", "ALIQUIP", "COMMODO",
	"CONSEQUAT", "DUIS", "AUTE", "IRURE", "REPREHENDE", "VOLUPTATE", "VELIT",
	"ESSE", "CILLUM", "FUGIAT", "NULLA", "PARIATUR", "EXCEPTEUR", "SINT",
	"OCCAECAT", "CUPIDATAT", "NON", "PROIDENT", "SUNT", "CULPA", "QUI",
	"OFFICIA", "DESERUNT", "MOLLIT", "ANIM", "EST", "LABORUM"]
const MAX_DIALOGUE_LINES := 4   # g.DIALOGUE_WINDOW.MAX_LINES

# generate_spell_sequences.gml:77-79 seeds + :34-40 group tables (spell bits per
# g_Create: 1 PROTECT / 2 JUMP / 4 LIFE / 8 FAIRY / 16 FIRE / 32 REFLECT / 64 ENIGMA)
const SEQ_SEED := {0: 32, 1: 64, 2: 64}   # RFLC (Kings Tomb) / SPEL (Carock2) / SPEL (Kasuto)
const SEQ_GROUP1 := [1, 2, 16]            # SPL_PRTC, SPL_JUMP, SPL_FIRE
const SEQ_GROUP2 := [4, 8]                # SPL_LIFE, SPL_FARY
const SEQ_GROUP3 := [32, 64]             # SPL_RFLC, SPL_SPEL


## GM generate_spell_sequences(count). For each of the 3 tablets: shuffle the
## groups, seed by tablet, add group1[0] if count>1, group2[0] if count>2, then a
## 4th (group1[1] for tablets 0/1, group3[0] for tablet 2) if count>3, then
## shuffle the whole sequence. Default new-game count = 4.
## Draws on the GM engine stream (GmEngineRng) in GML order: the three group
## lists are created ONCE and re-shuffled in place per tablet (:3-8, :26-28),
## the sequence is shuffled (:67), then get_random_lorem_dlg(count, 1)
## shuffles a copy of dl_LOREM (get_random_lorem_dlg.gml:10-12) and takes its
## first `count` words as the Hylian page (spell_hylian).
## Pure: returns {"sequences": tablet -> Array[int], "hylian": tablet ->
## Array[String]} and leaves the live save data alone.
static func roll_spell_sequences(count: int) -> Dictionary:
	count = mini(maxi(count, 1), 4)                  # GM clamp(arg, 1, 4) (:2)
	var sequences := {}
	var hylian := {}
	var g1: Array = SEQ_GROUP1.duplicate()
	var g2: Array = SEQ_GROUP2.duplicate()
	var g3: Array = SEQ_GROUP3.duplicate()
	for i in 3:
		GmEngineRng.shuffle(g1)
		GmEngineRng.shuffle(g2)
		GmEngineRng.shuffle(g3)
		var seq: Array[int] = [int(SEQ_SEED[i])]
		if count > 1: seq.append(int(g1[0]))
		if count > 2: seq.append(int(g2[0]))
		if count > 3:
			seq.append(int(g3[0]) if i == 2 else int(g1[1]))
		GmEngineRng.shuffle(seq)
		sequences[i] = seq
		var lorem: Array = LOREM.duplicate()
		GmEngineRng.shuffle(lorem)
		var words: Array[String] = []
		for j in mini(seq.size(), MAX_DIALOGUE_LINES):   # clamp(_LINES, 1, MAX_LINES)
			words.append(str(lorem[j]))
		hylian[i] = words
	return {"sequences": sequences, "hylian": hylian}


## generate_spell_sequences(count) into the live save data (replaces all 3).
static func generate_spell_sequences(count := 4) -> void:
	var roll := roll_spell_sequences(count)
	spell_sequences = roll.sequences
	spell_hylian = roll.hylian


## The tablet's Hylian page words (generate_spell_sequences:83,91
## `_Spell_SequenceNN_Dialogue_Hylian`): one lorem word per line.
static func spell_hylian_words(tablet: int) -> Array:
	spell_sequence(tablet)                           # generate if missing
	if not spell_hylian.has(tablet):
		spell_hylian[tablet] = legacy_hylian_words(
			spell_sequences.get(tablet, []), tablet)
	return spell_hylian[tablet]


## SAVE COMPAT, not GM: the words every port version before `_Quest_Puzzles_Set`
## was written showed for a tablet (npc.gd derived them from the sequence with
## a private generator). Saves from those versions keep the page the player
## already saw. Do not change this derivation.
static func legacy_hylian_words(bits: Array, tablet: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(bits) + ":" + str(tablet))
	var pool := LOREM.duplicate()
	var words: Array[String] = []
	for i in maxi(bits.size(), 1):
		words.append(str(pool.pop_at(rng.randi() % pool.size())))
	return words


## The required spell-bit sequence for tablet 0/1/2. Generated at the file
## start; boots that skip FileSelect (--scene, F9) generate on first use.
static func spell_sequence(tablet: int) -> Array:
	if spell_sequences.is_empty():
		_adopt_missing_puzzles(roll_puzzles(puzzle_spell_count()))
	return spell_sequences.get(tablet, [])


## NPC_C completion latch (f.dm_quests[dk_spawn+"_Complete"], NPC_C_update:59).
static func mark_spell_seq_done(scene: String, idx: int) -> void:
	spell_seq_done["%s:%d" % [scene, idx]] = true


static func is_spell_seq_done(scene: String, idx: int) -> bool:
	return spell_seq_done.get("%s:%d" % [scene, idx], false)


## Boulder-Circle break order (GM f.dm_quests _Boulder_Circle_Order01..08,
## new_quest_init_puzzles.gml:20-52): shuffled ONCE per new save. Element i =
## the compass index (1=N, 2=NE, 3=E, 4=SE, 5=S, 6=SW, 7=W, 8=NW) that must be
## the (i+1)-th boulder broken — compared against dl_BoulderCircle_broke_order
## (Overworld_Step.gml:228-238; the boulder list is authored in the same
## compass order, so list-index+1 == compass index). boulder_dialogue keeps the
## paired _OrderNN_Dialogue hint strings (consumed by update_Dialogue.gml:289 —
## the quest-dialogue port's hook). Same determinism note as spell_sequences:
## GM shuffles with its randomize()-seeded menu RNG, so contents can't
## byte-match a specific GM save; stable once generated per save.
static var boulder_order: Array = []          # 8 compass indices, break order
static var boulder_dialogue: Array = []       # 8 compass names, same order

const BOULDER_COMPASS := ["NORTH", "NORTH EAST", "EAST", "SOUTH EAST",
	"SOUTH", "SOUTH WEST", "WEST", "NORTH WEST"]   # new_quest_init_puzzles:23-30


## GM new_quest_init_puzzles(count): shuffle a copy of the compass list (:14-16);
## Order(i+1) = 1 + index of the shuffled name in the ORIGINAL list, the name
## itself is the dialogue hint (:20-33); then generate_spell_sequences (:38).
## Pure (returns the roll), so the randomizer's logic (Rando_generate:239-240)
## and the file start (FileSelect_Step:113-128) get the same result from the
## same seed. The caller seeds GmEngineRng.
static func roll_puzzles(count: int) -> Dictionary:
	var rnd: Array = BOULDER_COMPASS.duplicate()
	GmEngineRng.shuffle(rnd)
	var order: Array = []
	for nm in rnd:
		order.append(BOULDER_COMPASS.find(nm) + 1)
	var out := roll_spell_sequences(count)
	out["boulder_order"] = order
	out["boulder_dialogue"] = rnd
	return out


## FileSelect_Step.gml:119-126 `_count`.
static func puzzle_spell_count() -> int:
	if setting("_Randomize_Item_Locations") > 0 \
			or setting("_Randomize_Spell_Locations") > 0:
		return RANDO_SPELL_SEQUENCE_COUNT
	return 4


## Take from `roll` only the puzzles this save does not hold yet, then latch
## `_Quest_Puzzles_Set`. On a fresh file that is all of them = GM; an older
## port save may hold one or both, and the player may have seen their clues.
static func _adopt_missing_puzzles(roll: Dictionary) -> void:
	if boulder_order.is_empty():
		boulder_order = roll.boulder_order
		boulder_dialogue = roll.boulder_dialogue
	if spell_sequences.is_empty():
		spell_sequences = roll.sequences
		spell_hylian = roll.hylian
	quests["_Quest_Puzzles_Set"] = 1


## FileSelect_Step.gml:108-159, run at file start BEFORE the final
## random_set_seed(_SEED) (:160): when `_Quest_Puzzles_Set` is unset, seed the
## engine stream (random_set_seed(_SEED) under `_USE_RANDO_SEED`, else
## randomize()) and run new_quest_init_puzzles(_count); then, when
## `_Target_Game_Order_Set` is unset, the 8-pass course shuffle continuing on
## the same stream. An unlatched older save still makes every draw, so a rando
## file's missing half matches its seed; what it already holds is kept.
static func file_start_puzzles(seed: int, use_rando_seed: bool) -> void:
	if _quest_int("_Quest_Puzzles_Set") == 0:
		if use_rando_seed:
			GmEngineRng.set_seed(seed)
		else:
			GmEngineRng.randomize_seed()
		_adopt_missing_puzzles(roll_puzzles(puzzle_spell_count()))
	target_game_order()                          # :131-159 (`_Set` latch inside)


const RANDO_SPELL_SEQUENCE_COUNT := 3   # global.Rando_SpellSequence_SPELL_COUNT (g_Create:99)


## GM val(dm_quests[key]) as an int (bool latches -> 0/1, strings -> 0).
static func _quest_int(key: String) -> int:
	var v = quests.get(key, 0)
	if v is bool:
		return 1 if v else 0
	if v is int:
		return v
	return 0


## Required break order. Generated at the file start and persisted; boots that
## skip FileSelect (--scene, F9) generate on first use.
static func boulder_order_arr() -> Array:
	if boulder_order.is_empty():
		_adopt_missing_puzzles(roll_puzzles(puzzle_spell_count()))
	return boulder_order


## Great-Palace crystal-barrier pillar states (GM f.dm_quests
## "<rm>_Barrier<i>_State"): "<scene>:<pillar>" -> 0 idle / 3 complete.
static var barriers := {}


static func barrier_state(scene: String, pillar: int) -> int:
	return int(barriers.get("%s:%d" % [scene, pillar], 0))


static func set_barrier_state(scene: String, pillar: int, st: int) -> void:
	barriers["%s:%d" % [scene, pillar]] = st


## GM Eyenocc puzzle-block sequence progress (f.dm_quests[dk_spawn +
## "_Sequence_Num"] = sequence_num — written Eyenocc_update.gml:26-29, read back
## Eyenocc_init2.gml:34). Unlike the boolean `quests` SET, this f.dm_quests key
## carries a VALUE: the packed sequence_num (hi-nibble = 1-based sequence index,
## lo-nibble = 1-based sub-step). Keyed by the port's per-spawn identity
## "<scene>:<idx>" (the pushables/barriers convention), value = int sequence_num.
## Additive save key (no SAVE_VERSION bump); a save predating it yields {} = every
## eye at sequence 0 (fresh), the same clean-start convention as the maps above.
static var eyenocc := {}


static func set_eyenocc_seq(scene: String, idx: int, seq_num: int) -> void:
	eyenocc["%s:%d" % [scene, idx]] = seq_num


static func get_eyenocc_seq(scene: String, idx: int) -> int:
	return int(eyenocc.get("%s:%d" % [scene, idx], 0))


## Maze-Island Moai turn-in progress (GM f.dm_quests[dk_spawn +
## "_Turned_In_Count"] = TurnedIn_count — Cutscene_MoaiOpenMouth_1_update.gml:48,
## read back init_2:72). A VALUED dm_quests key (like eyenocc): "<scene>:<idx>" ->
## turned-in count. Additive save key (no SAVE_VERSION bump); a save predating it
## yields {} = zero turned in (fresh), the clean-start convention.
static var moai := {}


static func moai_turned_in(scene: String, idx: int) -> int:
	return int(moai.get("%s:%d" % [scene, idx], 0))


static func set_moai_turned_in(scene: String, idx: int, n: int) -> void:
	moai["%s:%d" % [scene, idx]] = n


## Solved PushableMatching / Secret01 challenges (GM keeps these in f.dm_quests: saved).
static var challenges := {}
## GM f.dm_challenges "<id>_Complete" (Challenge_SwitchB ver 1, BlockConfiguration ver 2):
## kept until a file is loaded. file_save.gml:60-86 does not write it, and
## set_save_props_def.gml:39 clears it at each file start.
static var session_challenges := {}
const SESSION_CHALLENGE_OBJS := ["Challenge_SwitchB", "Challenge_BlockConfiguration"]


static func set_challenge(scene: String, idx: int) -> void:
	challenges["%s:%d" % [scene, idx]] = true


static func set_session_challenge(scene: String, idx: int) -> void:
	session_challenges["%s:%d" % [scene, idx]] = true


static func challenge_done(scene: String, idx: int) -> bool:
	var k := "%s:%d" % [scene, idx]
	return challenges.get(k, false) or session_challenges.get(k, false)


## Port versions before 2026-12-24 saved the session ones as well.
static func _saved_by_mistake(key: String) -> bool:
	var rows := _spawn_rows(SceneLoader.load_json("res://data/spawns.json"),
		key.get_slice(":", 0))
	var i := int(key.get_slice(":", 1))            # counted from 1
	return i >= 1 and i <= rows.size() \
		and str(rows[i - 1].get("obj", "")) in SESSION_CHALLENGE_OBJS


## GM f.dm_quests named-key flags (the ones keyed by a fixed quest datakey, not a
## per-spawn dk_spawn): the three self-latching shortcut doors opened by
## Exit_construct's reen-latch (_MidoChurch_Open / _FastTravel02_Open /
## _FastTravel03_Open, Exit_construct.gml:78/86/94) + the town quest-complete
## flags read by quest_is_complete (_Bridge_Qualified / _Nabooru_Quest_Complete,
## written by future waves). String key -> true (a set).
static var quests := {}

## GM global.QuestTimer_time (usec), persisted as "_Quest" + hex(quest_num) +
## "_Duration" (file_save.gml:63, file_load.gml:23-24). The 1B ending tableau
## shows it as H:MM:SS (Cutscene_GameEnd_1B_draw.gml:99-111). Accumulated by
## Main._quest_timer_tick (W8); additive save key (no SAVE_VERSION bump).
static var quest_duration := 0

## Quest-1 duration kept dormant across the New Game+ rollover (GM keeps the
## `_Quest01_Duration` file key beside `_Quest02_Duration`, file_save.gml:63
## model — no reader once quest_num == 2; task #205 S6). Additive save key.
static var quest_dur_q1 := 0


static func set_quest(key: String) -> void:
	quests[key] = true


## `_Target_Game_Order` (FileSelect_Step.gml:131-159; task #206 M1): live GM
## save behavior — generated once per quest (`_Set` latch), the per-quest
## 10-course list shuffled 8 TIMES with every pass appended as 2-hex ids =
## a 160-char order string, plus the `_Reset` refill backup. The only
## consumer is the MiniGameA gallery (cut content in GM — the port's
## --minigame debug lane). Generated by file_start_puzzles; the debug lane
## skips FileSelect and generates at first read.
static func target_game_order() -> String:
	if not quests.get("_Target_Game_Order_Set", false):
		quests["_Target_Game_Order_Set"] = true
		var base: Array = [2, 6, 9, 9, 10, 11, 11, 4, 5, 8] if quest_num == 1 \
			else [4, 4, 5, 5, 8, 8, 8, 3, 7, 13]   # :137-144
		var order := ""
		for i in 8:                                # 8 shuffle passes (:147-154)
			GmEngineRng.shuffle(base)
			for v in base:
				order += "%02X" % int(v)
		quests["_Target_Game_Order_Reset"] = order
		quests["_Target_Game_Order"] = order
	return str(quests.get("_Target_Game_Order", ""))


## MiniGameA_init.gml:44-58: peel one 2-hex course id per play (remainder
## written back); an EXHAUSTED order refills from `_Reset` and THIS play
## runs the default course (case 0 — GM :55-58 leaves _CASE unset).
static func target_game_next_case() -> int:
	var data := target_game_order()
	if data != "":
		var c := ("0x" + data.substr(0, 2)).hex_to_int()
		quests["_Target_Game_Order"] = data.substr(2)
		return c
	quests["_Target_Game_Order"] = str(quests.get("_Target_Game_Order_Reset", "00"))
	return 0


## GM `val(dm_quests[key])` truthiness: bools as-is, numbers > 0, a non-empty
## string set.
static func has_quest(key: String) -> bool:
	var v = quests.get(key, false)
	if v is bool:
		return v
	if v is int:
		return v > 0
	if v is String:
		return not v.is_empty()
	return v != null


static func mark_explored(scene: String, page: int) -> void:
	explored[scene + "_p" + str(page)] = true


static func is_explored(scene: String, page: int) -> bool:
	return explored.get(scene + "_p" + str(page), false)


static func mark_consumed(scene: String, spawn_i: int) -> void:
	if not consumed.has(scene):
		consumed[scene] = []
	if spawn_i not in consumed[scene]:
		consumed[scene].append(spawn_i)


static func is_consumed(scene: String, spawn_i: int) -> bool:
	return consumed.has(scene) and spawn_i in consumed[scene]


## The saved map with whole row numbers: JSON brings floats, and `4 in [4.0]` is false.
static func _consumed_rows(saved) -> Dictionary:
	var out := {}
	for room in _map(saved):
		var rows: Array = []
		for i in _list(saved[room]):
			if _is_num(i) and int(i) not in rows:
				rows.append(int(i))
		if not rows.is_empty():
			out[str(room)] = rows
	return out


## A save from before `dolls` was kept: the doll rows among the taken items.
static func _old_dolls() -> int:
	if consumed.is_empty():
		return 0
	var db := SceneLoader.load_json("res://data/spawns.json")
	var n := 0
	for room in consumed:
		var rows := _spawn_rows(db, room)
		for i in consumed[room]:                     # counted from 1
			if int(i) in range(1, rows.size() + 1) \
					and str(rows[int(i) - 1].get("obj", "")) == "ItmG0":
				n += 1
	return n


## Vector2i doesn't JSON-serialize; encode the pushable map as "<scene>:<idx>" ->
## [x, y] for the save, re-hydrated to Vector2i in load_save().
static func _encode_pushables() -> Dictionary:
	var out := {}
	for k in pushables:
		var v: Vector2i = pushables[k]
		out[k] = [v.x, v.y]
	return out


## A save from before the crystals had bits: the palace count and, in `consumed`, which
## statues were used (their room and spawn row).
const _OLD_STATUES := {"_PalcA_D": 5, "_PalcB_14": 5, "_PalcC_E": 8, "_PalcD_D": 6,
	"_PalcE_6": 8, "_PalcF_16": 6}

static func _old_crystals(data: Dictionary) -> int:
	var bits := 0
	var used := _map(data.get("consumed"))
	for i in 6:
		var room: String = _OLD_STATUES.keys()[i]
		for v in _list(used.get(room)):
			if _num(v) == _OLD_STATUES[room]:
				bits |= 1 << i
	var want := clampi(_num(data.get("palaces")), 0, 6)
	for i in 6:                                # placed some other way: the first free ones
		var have := 0
		for j in 6:
			have += (bits >> j) & 1
		if have < want and not (bits >> i) & 1:
			bits |= 1 << i
	return bits


## `save_house`: update_Dialogue.gml:52-55, the save house also counts the XP still running
## in or out. CONTINUE / SAVE stores the plain XP (ContinueSaveScreen_step.gml:47).
## True: all of it is on the disk, the found hints as well.
static func save(scene: String, save_house := false) -> bool:
	var xp: int = Player.xp
	if save_house:
		xp = clampi(Player.xp + Player.xp_pending - Player.xp_drain, 0, 9999)
	if not write_text(slot_path(current_slot), JSON.stringify(_run_data(scene, xp))):
		return false
	print("SAVED ", scene, " (slot ", current_slot, ")")
	# file_save.gml:101-118: merge the found-hint recorder into the rando
	# sidecar's TOP level as a JSON-encoded `_Found_Hint` string — only when
	# non-empty and the file runs item rando (GM-exact gates).
	if not RandoData.hints_recorder.is_empty() \
			and setting("_Randomize_Item_Locations") != 0:
		var full := read_json(RandoData.sidecar_path(current_slot))
		if not full.is_empty():
			full["_Found_Hint"] = JSON.stringify(RandoData.hints_recorder)
			RandoData.full = full
			return write_text(RandoData.sidecar_path(current_slot), JSON.stringify(full))
	return true


## The running game as it stands in its slot file.
static func _run_data(scene: String, xp: int) -> Dictionary:
	return {
		"scene": scene,                    # for the F9 debug reload only
		"save_town": cont_town,
		# slot-card fields (GM file_save keeps save_name/quest_num/death_count
		# in the same per-slot file; FS_set_stats reads them for the cards)
		"save_created": 1, "save_name": save_name, "quest_num": quest_num,
		"deaths": Player.death_count,
		"hp": Player.hp, "xp": xp, "keys": Player.keys_by_dungeon,
		# monotone acquired-key counters (GM `_KEY<d><i>_Acquired` flags;
		# the hold-Y keys view's left column). Additive key.
		"keys_acquired": Player.keys_acquired_by_dungeon,
		"items": Player.items, "mp": Player.mp,
		"hp_max": Player.HP_MAX, "mp_max": Player.MP_MAX,
		# GM 32-scale container pieces (get_stat_max = (pieces div 3)*32)
		"cont_pieces_hp": Player.cont_pieces_hp, "cont_pieces_mp": Player.cont_pieces_mp,
		"lives": Player.lives, "dolls": dolls, "start_dolls": start_dolls,
		"palaces": Player.palaces_done,
		"crystals": Player.crystals,      # SDNAME_crystals
		"spells": Player.spells_learned, "atk": Player.atk_level,
		"mag": Player.level_mag, "lif": Player.level_lif,   # earned magic/life levels
		"skills": Player.skills,          # bit1 downthrust / bit2 upthrust (SDNAME_skills)
		# cucco progression (file_save.gml:77-78): the skill bundle + the
		# CuccoSpell2 acquisition. _Active is deliberately NOT saved (GM: a
		# load always boots human). Additive keys (no SAVE_VERSION bump).
		"cucco_skills": Player.cucco_skills,
		"cucco2": Player.cucco2_acquired,
		"ver": SAVE_VERSION,              # schema version (room-keyed consumed/explored = v2)
		"consumed": consumed, "explored": explored,
		# NPC_C spell-sequence tablets (generated once, then stable) + completion latches
		"spell_sequences": spell_sequences, "spell_seq_done": spell_seq_done,
		"spell_hylian": spell_hylian,
		# GM f.dm_quests / f.dm_kakusu progress maps (f.dm_challenges = session_challenges
		# is not saved). Additive keys (no SAVE_VERSION bump).
		# pushables holds Vector2i, which JSON can't carry -> encode each as [x,y].
		"pushables": _encode_pushables(),
		"pushable_rooms": pushable_rooms.duplicate(),
		"kakusu": kakusu, "barriers": barriers, "challenges": challenges,
		"quests": quests, "moai": moai,
		# GM Eyenocc puzzle-block progress (f.dm_quests[dk_spawn+"_Sequence_Num"]);
		# valued map (int sequence_num), additive key (no SAVE_VERSION bump)
		"eyenocc": eyenocc,
		# GM `_Quest01_Duration` (file_save.gml:63) — the quest clock (W8)
		"quest_dur": quest_duration,
		# dormant q1 clock after the rollover (GM keeps both keys; #205 S6)
		"quest_dur_q1": quest_dur_q1,
		# Boulder-Circle order (f.dm_quests _Boulder_Circle_Order01..08 +
		# _Dialogue; generated once, then stable — like spell_sequences)
		"boulder_order": boulder_order, "boulder_dialogue": boulder_dialogue,
		# RANDO settings snapshot + per-quest seeds (GM `_Save_File_Settings`
		# + `_File_Seed_Quest<N>` live in the same slot file)
		"file_settings": file_settings, "file_seeds": file_seeds,
	}


## Returns the saved scene name, or "" when no save exists.
static func load_save() -> String:
	ensure_slots()
	var data := read_json(slot_path(current_slot))
	if data.is_empty():
		session_challenges = {}
		RandoData.clear()          # no file -> no overlay (file_load clears first)
		return ""
	_hydrate(data)
	print("LOADED ", data.get("scene", ""), " (slot ", current_slot, ")")
	return _text(data.get("scene"))


## A slot file into the running game. Every field is set, whatever the file holds: nothing of
## the game played before may stay.
static func _hydrate(data: Dictionary) -> void:
	session_challenges = {}                      # set_save_props_def.gml:39
	# slot-card statics (GM f.save_name / f.quest_num / f.death_count)
	save_name = _text(data.get("save_name"), "LINK    ")
	quest_num = clampi(_num(data.get("quest_num"), 1), 1, 2)     # file_load.gml:22
	Player.death_count = _num(data.get("deaths"))
	# GM 32-scale container pieces. Pre-conversion saves stored the 16-scale
	# hp_max (64 = 4 cells): derive pieces = (old_max/16)*3, clamped [9,27], so
	# an old file keeps its earned containers. recompute_stat_max sets HP_MAX.
	Player.cont_pieces_hp = clampi(_num(data.get("cont_pieces_hp"),
			(_num(data.get("hp_max"), 64) / 16) * 3), mini(9, Balance.start("hearts", 3, 1, 9) * 3), Player.CONT_PIECE_MAX)
	Player.cont_pieces_mp = clampi(_num(data.get("cont_pieces_mp"),
			(_num(data.get("mp_max"), 64) / 16) * 3), mini(9, Balance.start("bottles", 3, 1, 9) * 3), Player.CONT_PIECE_MAX)
	Player.recompute_stat_max()
	# clamp to the (possibly migrated) cap so an old over-scale hp can't exceed max
	Player.hp = mini(_num(data.get("hp"), Player.HP_MAX), Player.HP_MAX)
	Player.xp = _num(data.get("xp"))
	# keys: per-dungeon dict (JSON keys arrive as strings -> int-ify);
	# pre-session-18 saves stored a single int -> migrate it to dungeon 1
	# (the only palace reachable in current playtests).
	var k = data.get("keys")
	Player.keys_by_dungeon = {}
	var kn := numbers(k)
	for dk in kn:
		Player.keys_by_dungeon[int(dk)] = kn[dk]
	if _num(k) > 0:
		Player.keys_by_dungeon[1] = _num(k)
	# acquired-key counters; a pre-R6b save has none -> seed from held
	# (best-effort migration, recorded)
	var ka = data.get("keys_acquired", null)
	Player.keys_acquired_by_dungeon = {}
	if ka is Dictionary:
		var kan := numbers(ka)
		for dk in kan:
			Player.keys_acquired_by_dungeon[int(dk)] = kan[dk]
	else:
		for dk in Player.keys_by_dungeon:
			Player.keys_acquired_by_dungeon[int(dk)] = \
				int(Player.keys_by_dungeon[dk])
	Player.items = _num(data.get("items"))
	Player.mp = mini(_num(data.get("mp"), Player.MP_MAX), Player.MP_MAX)
	Player.lives = _num(data.get("lives"), 3)
	Player.crystals = int(data["crystals"]) if _is_num(data.get("crystals")) else _old_crystals(data)
	Player.spells_learned = _num(data.get("spells"), 1)
	Player.atk_level = clampi(_num(data.get("atk"), 1), 1, 9)    # file_load.gml:25-27
	Player.level_mag = clampi(_num(data.get("mag"), 1), 1, 9)
	Player.level_lif = clampi(_num(data.get("lif"), 1), 1, 9)
	Player.skills = _num(data.get("skills"))     # down/up-thrust from the town masters
	# cucco progression (file_load.gml:35-36). _Active stays false: a load
	# always boots human (g_Room_Start:712-737 re-ORs only while Active).
	Player.cucco_skills = _num(data.get("cucco_skills"))
	Player.cucco2_acquired = _num(data.get("cucco2")) != 0
	Player.cucco2_active = false
	# consumed/explored are per-spawn maps keyed by room in v2+. A pre-v2 save keyed
	# them by tile file, which mis-resolves against the new room keys -> drop them
	# (one-time clean-reset; scalar progress above is preserved).
	if _num(data.get("ver"), 1) >= SAVE_VERSION:
		consumed = _consumed_rows(data.get("consumed"))
		explored = _flags(data.get("explored"))
	else:
		consumed = {}
		explored = {}
	dolls = int(data["dolls"]) if _is_num(data.get("dolls")) else _old_dolls()
	start_dolls = _num(data.get("start_dolls"))     # older files: every doll stays in the world
	# spell sequences: JSON re-keys the int tablet indices as strings -> int-ify so
	# the tablet lookup (spell_sequence(0/1/2)) matches. Kept regardless of ver
	# (independent of the room-keyed consumed/explored migration). One that is no list of
	# numbers: none of them counts, the file start rolls all three again.
	spell_sequences = {}
	var ss := _map(data.get("spell_sequences"))
	for tk in ss:
		var arr: Array[int] = []
		for b in _list(ss[tk]):
			if _is_num(b):
				arr.append(int(b))
		if arr.is_empty() or arr.size() != ss[tk].size() or not str(tk).is_valid_int():
			spell_sequences = {}
			break
		spell_sequences[int(tk)] = arr
	spell_seq_done = _flags(data.get("spell_seq_done"))
	spell_hylian = {}
	var sh := _map(data.get("spell_hylian"))
	for hk in sh:
		var words: Array[String] = []
		for wv in _list(sh[hk]):
			if wv is String:
				words.append(wv)
		if not words.is_empty():
			spell_hylian[int(hk)] = words
	# Progress maps (additive keys; loaded UNCONDITIONALLY like spell_sequences —
	# they never existed in an older save so there's no re-keying migration, and a
	# save that predates this field just yields the empty {} default = clean start,
	# mirroring the consumed/explored reset). JSON typing: pushables [x,y] -> Vector2i;
	# barriers ints; kakusu's "_Defeated_Count" and "<NN>_Sprite_Type" ints (its other
	# values are the true defeat flags); challenges/quests are true-latch sets.
	pushables = {}
	var pp := _map(data.get("pushables"))
	for pk in pp:
		var a := _list(pp[pk])
		if a.size() >= 2 and _is_num(a[0]) and _is_num(a[1]):
			pushables[str(pk)] = Vector2i(int(a[0]), int(a[1]))
	pushable_rooms = {}
	var pr := _map(data.get("pushable_rooms"))
	for pk in pr:
		if pr[pk] is String:
			pushable_rooms[str(pk)] = pr[pk]
	kakusu = {}
	var kk := _map(data.get("kakusu"))
	# Kakusu_update_defeated.gml:6-9, file_load.gml:53-54. Saves of before kept `true` for
	# a look: that is none, so the Moai picks his own.
	for kx in kk:
		var ks := str(kx)
		if not _is_num(kk[kx]):
			continue
		if ks.ends_with("_Sprite_Type"):
			if not kk[kx] is bool:
				kakusu[ks] = int(kk[kx])
		else:
			kakusu[ks] = int(kk[kx]) if ks == "_Defeated_Count" else true
	barriers = numbers(data.get("barriers"))
	challenges = {}
	for cx in _flags(data.get("challenges")):
		if not _saved_by_mistake(str(cx)):
			challenges[str(cx)] = true
	# values are kept (bool latches, ints like `_MerchantNN01_Paid` /
	# `_Quest_Puzzles_Set`, strings like `_Target_Game_Order`); JSON numbers
	# arrive as floats -> int-ify
	quests = {}
	var qq := _map(data.get("quests"))
	for qx in qq:
		var qv = qq[qx]
		if qv is bool or qv is String:
			quests[str(qx)] = qv
		elif _is_num(qv):
			quests[str(qx)] = int(qv)
	# port versions before Wave 6 left the awake Zelda's bottle lying in her room
	if quest_num >= 2 and Player.items & 0x200000:
		quests[ZeldaNPC.BOTTLE_QUEST] = 1
	# port versions before Wave 5 coerced every value to `true` on load, which
	# destroyed the course-order strings: drop them so the order re-rolls
	if not (quests.get("_Target_Game_Order", "") is String
			and quests.get("_Target_Game_Order_Reset", "") is String):
		for tk in ["_Set", "", "_Reset"]:
			quests.erase("_Target_Game_Order" + tk)
	# an unlatched save predates displayed `spell_hylian` data: its tablets
	# showed the legacy words, whatever the file says
	if _quest_int("_Quest_Puzzles_Set") == 0:
		spell_hylian = {}
		for t in spell_sequences:
			spell_hylian[t] = legacy_hylian_words(spell_sequences[t], t)
	# Moai turn-in counts (valued dm_quests key; JSON numbers arrive as floats
	# -> int-ify). Additive key: a save predating it yields {} = zero turned in.
	moai = numbers(data.get("moai"))
	# Eyenocc sequence progress (valued quest key; JSON numbers arrive as floats
	# -> int-ify). Additive key: a save predating it yields {} = every eye fresh.
	eyenocc = numbers(data.get("eyenocc"))
	quest_duration = _num(data.get("quest_dur"))     # file_load.gml:23-24
	quest_dur_q1 = _num(data.get("quest_dur_q1"))    # dormant q1 clock (#205 S6)
	# Boulder-Circle order: JSON numbers arrive as floats -> int-ify. A save
	# without the field yields [] = generated at the file start (additive key), and so
	# does one that is not the eight directions, each once.
	boulder_order = []
	var bo := _list(data.get("boulder_order"))
	for i in range(1, 9):
		if bo.size() == 8 and (float(i) in bo or i in bo):
			boulder_order.append(int(bo[i - 1]))
	if boulder_order.size() != 8:
		boulder_order = []
	# the hints are the names of that order (new_quest_init_puzzles.gml:20-33)
	boulder_dialogue = boulder_order.map(func(at: int) -> String: return BOULDER_COMPASS[at - 1])
	cont_town = _num(data.get("save_town"))          # file_load.gml:48
	# RANDO settings + seeds (file_load.gml:66-77) — hydrated BEFORE the
	# sidecar load because the R4 applies gate on the settings.
	file_settings = numbers(data.get("file_settings"))
	file_seeds = {}
	var fq := numbers(data.get("file_seeds"))
	for qk in fq:
		file_seeds[int(qk)] = fq[qk]
	# RANDO sidecar (file_load.gml:78-262): load the active quest's overlay
	# from `save_<n>_Rando_Data.txt` + run the load-time table applies. A
	# missing sidecar clears to the no-op provider (today's behavior).
	# UNCREATED gate (session 40t, the 40j defect candidate): GM cannot pair
	# a sidecar with an UNREGISTERED slot — register_file:142-147 is the only
	# sidecar writer and the Main-screen start resets every rando table to
	# defaults before file_load (FileSelect_Main_update:26-37) — so a foreign
	# on-disk sidecar (the --rando-gen debug lane writes one without
	# registering) must NOT load for a save_created=0 slot. The explicit
	# debug lanes keep their override (main.gd --rando-file contract:
	# load_save re-loads debug_file).
	if RandoData.debug_file == "" and _num(data.get("save_created")) == 0:
		RandoData.clear()
	else:
		RandoData.load_for_slot(current_slot, quest_num)
	# g_Room_Start.gml:392-415, after file_load.gml:170-183 has set this file's level costs
	Player.recompute_xp_next_on_load()
