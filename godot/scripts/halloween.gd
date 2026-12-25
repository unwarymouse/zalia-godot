class_name Halloween
extends Object
## The "IT'S HALLOWEEN?" seasonal flag (global.Halloween1_enabled) —
## DISGUISE_COSTUME_PLAN D1 (HALLOWEEN_THEME_PLAN H1 pulled forward).
##
## GM boot default (g_Create.gml:55): `current_month == 10 && current_day ==
## 31` — auto-ON every real October 31st. The pref `_Halloween01`
## (save_game_pref.gml:22 / load_game_pref.gml:133-137) OVERRIDES the date
## default only when a saved value exists; an absent key keeps the date
## default — mirror exactly (OptionsMenu.load_prefs checks has()).
##
## Toggling the OTHER row flips + saves eagerly but NEVER re-themes live —
## every consumer applies at the next room start (OptionsMenu_Other_update
## .gml:173-185). Current consumers: the town DISGUISE costume
## (player.disguise_enabled, armed per room entry in main.populate); the
## rest of the theme (decor/audio/dialogue/palettes) lands with the
## HALLOWEEN_THEME_PLAN slices.

static var enabled := false


## g_Create.gml:55 verbatim — called once at boot BEFORE load_prefs.
static func is_oct31() -> bool:
	var d := Time.get_date_dict_from_system()
	return int(d.month) == 10 and int(d.day) == 31


## The 7-town costume list (g_Room_Start.gml:249-255 — deliberately OMITS
## _Old_Kasuto, unlike the 8-town palette list; the Bulblin/MASK arm is
## TownB, out of scope).
const COSTUME_TOWNS := ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru",
	"_Darunia", "_New_Kasuto"]

## The 8-town list of the palette re-skin + candy houses (p_Room_Start.gml
## :186 / update_Dialogue.gml:697 — COSTUME_TOWNS plus _Old_Kasuto).
const THEME_TOWNS := ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru",
	"_Darunia", "_New_Kasuto", "_Old_Kasuto"]

## dl_Halloween_TOWN_MUSIC (Audio_Create.gml:2851-2869; ids 173/195/193
## leader-resolved via extracted/meta/sounds.json). Shuffled once and dealt
## one per town at every room start while coming_from is FILE or CONT
## (Audio_Room_Start.gml:95-109), Halloween on or off.
const TOWN_MUSIC_POOL := ["mus_Wyng1_MazeIsland_Body.ogg",
	"mus_IsabelleChiming_OldKasuto.ogg", "mus_Wyng1_OldKasuto_Body.ogg",
	"mus_Z1_Dungeon_Triangle_1a.wav",
	"mus_Castlevania2_BloodyTears_Body.ogg", "mus_Castlevania2_Town_Body.ogg"]
static var _town_music := {}


static func deal_town_music() -> void:
	var pool := TOWN_MUSIC_POOL.duplicate()
	GmEngineRng.shuffle(pool)                # ds_list_shuffle (:99)
	for i in COSTUME_TOWNS.size():
		_town_music[COSTUME_TOWNS[i]] = pool[i % pool.size()]   # :104 _i % 6


static func town_music_file(town: String) -> String:
	if _town_music.is_empty():
		deal_town_music()                    # a room opened without a file start
	return str(_town_music.get(town, ""))


## The dialogue indirection map (init_data_dialogue.gml:1319-1486 ->
## data/halloween_dialogue_remap.json): normalKey -> the spooky block.
## Applied where dlg keys resolve (NPC.make) — GM remaps at townsfolk spawn
## AND talk time (Spawner_NPC_update:170-173 / update_Dialogue:241-247);
## the port resolves pages at make-time (same visible result per room).
static var _remap := {}


static func remap_dlg(key: String) -> String:
	if not enabled:
		return key
	if _remap.is_empty():
		var f := ModFiles.open("res://data/halloween_dialogue_remap.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_remap = d
		if _remap.is_empty():
			_remap = {"__none__": ""}
	return str(_remap.get(key, key))


## The town BGR re-skin ramps (p_Room_Start.gml:184-271 ->
## data/halloween_palettes.json, baked w/ GM BGR->RGB): 4 slices x 4 colors
## = the BGR1..BGR4 layer palettes; houses share the _House variant. (The
## _mob_pal ramp is a recorded DEFER — the port mob materials are shared
## statics; see DEFERRED.md.)
static var _ramps := {}


static func town_ramp(town: String, is_house: bool) -> Array:
	if _ramps.is_empty():
		var f := ModFiles.open("res://data/halloween_palettes.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_ramps = d
		if _ramps.is_empty():
			_ramps = {"__none__": []}
	var r = _ramps.get("_House" if is_house else town, [])
	return r if r is Array else []
