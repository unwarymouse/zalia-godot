class_name RandoInfo
## The randomizer panel of the MAIN page (FileSelect_build_surfaces_2.gml): the settings of
## the file under the cursor, down the left and right edge of the view.

const XL1 := 2                   # _Area1_XL + _Area_PAD
const XC1 := 64
const XL2 := 354                 # viewW - 128 + _Area_PAD
const XC2 := 416
const LINE := 7                  # _DIST2, a line of the 6x6 font
const PAD := 4                   # _DIST3
const LIMIT := 21                # _char_limit, 128 div 6


## The `_Save_File_Settings` of file `n`, or nothing when the file has no panel
## (FileSelect_refresh_save_file_rando_info.gml:37-59). A file that is only Hard has a panel of
## one line, the port's own.
static func settings_of(n: int) -> Dictionary:
	var setts := SaveGame.numbers(SaveGame.read_json(SaveGame.slot_path(n)).get("file_settings"))
	for k in FileSelect.USE_RANDO_SEED_KEYS:
		if int(setts.get(k, 0)) > 0:
			return setts
	return {HardMode.SETTING: 1} if int(setts.get(HardMode.SETTING, 0)) == 1 else {}


## The panel as elements. `phase` is the flash of the crystal.
static func layout(file_name: String, setts: Dictionary, seed_v: int, phase := 0) -> Array:
	var out := []
	if setts.size() == 1 and setts.has(HardMode.SETTING):
		return [_line(XL1, 8, file_name), _line(XL1, 8 + LINE, "-".repeat(LIMIT)),
			_line(XL1, 8 + 2 * LINE + PAD + 1, "DIFFICULTY: HARD")]
	for x in [XL1, XL2]:
		out.append(_line(x, 8, file_name + " - RANDO INFO"))
		out.append(_line(x, 8 + LINE, "-".repeat(LIMIT)))
	_left(out, setts, seed_v)
	_right(out, setts, phase)
	return out


static func _line(x: int, y: int, s: String) -> Dictionary:
	return RandoUI.text(x, y, s, RandoUI.FONT2, RandoUI.MENU1)


static func _game(x: int, y: int, s: String) -> Dictionary:
	return RandoUI.text(x, y, s, RandoUI.GAME, RandoUI.MENU1)


static func _title(xc: int, y: int, s: String) -> Dictionary:
	return RandoUI.text(xc - s.length() * 3, y, s, RandoUI.FONT3_1, RandoUI.MENU1)


static func _left(out: Array, setts: Dictionary, seed_v: int) -> void:
	var on := func(k: String) -> bool: return int(setts.get(k, 0)) > 0
	var y := 8 + LINE + PAD + LINE + 1
	out.append(_line(XL1, y, "SEED:"))
	out.append_array(RandoUI.seed_icons(XL1 + 5 * 6 + 6, y + PAD - 1, seed_v, 2))
	y += PAD * 2
	if on.call(HardMode.SETTING):
		y += LINE
		out.append(_line(XL1, y, "DIFFICULTY: HARD"))
	if on.call("_Randomize_Item_Locations"):
		y += LINE + 3
		out.append(_title(XC1, y, "_ITEM RANDO_"))
		var lines := []
		if on.call("_LimitObscure"):
			lines.append("LIMIT OBSCURE LOCATIONS".left(LIMIT - 2) + "..")
		lines.append("DARKROOM DIFFICULTY:%d" % int(setts.get("_DarkRoom_Difficulty", 0)))
		if on.call("_Item_Location_Hint"):
			lines.append("ITEM LOCATION HINTS")
		if on.call("_Zelda_Hint"):
			lines.append("ZELDA HINT: "
				+ ["", "FLUTE", "ALLKEY", "JUMP TOWN"][int(setts["_Zelda_Hint"])])
		lines.append("SHUFFLE POOL:")
		y = _lines(out, XL1, y, lines)
		for p in [["_Randomize_Item_Locations", " ITEM LOCATIONS"],
				["_Randomize_PBAG_Locations", " PBAG LOCATIONS"],
				["_Randomize_Key_Locations", " KEY LOCATIONS"]]:
			if on.call(p[0]):
				y += LINE
				out.append(RandoUI.text(XL1, y, p[1], RandoUI.FONT3_1, RandoUI.BGR1))
	y += PAD
	if on.call("_Randomize_Spell_Locations") or on.call("_Randomize_Spell_Cost"):
		y += LINE + 2
		out.append(_title(XC1, y, "_SPELL RANDO_"))
		y = _lines(out, XL1, y, _named(setts, [["_Randomize_Spell_Cost", "SPELL COSTS"],
			["_Randomize_Spell_Locations", "SPELL LOCATIONS"]]))
	y += PAD
	if on.call("_Randomize_Dungeon_Locations") or on.call("_Randomize_Dungeon_Boss") \
			or on.call("_Randomize_Dungeon_Room"):
		y += LINE + 2
		out.append(_title(XC1, y, "_DUNGEON RANDO_"))
		y = _lines(out, XL1, y, _named(setts, [
			["_Randomize_Dungeon_Locations", "DUNGEON LOCATIONS"],
			["_Randomize_Dungeon_Boss", "DUNGEON BOSSES"]]))
	y += PAD
	if on.call("_Randomize_Town_Locations"):
		y += LINE + 2
		out.append(_title(XC1, y, "_TOWN RANDO_"))
		y = _lines(out, XL1, y, ["TOWN LOCATIONS"])
	y += PAD
	if on.call("_Randomize_Enemy_Method"):
		y += LINE + 2
		out.append(_title(XC1, y, "_ENEMY RANDO_"))
		_lines(out, XL1, y, ["ENEMY DIFFICULTY: %d" % int(setts.get("_Randomize_Enemy_Difficulty", 0)),
			"SPAWN LOCATIONS" if int(setts["_Randomize_Enemy_Method"]) == 1 else "ENEMY TYPES"]
			+ _named(setts, [["_Randomize_Enemy_Spawner", "SPAWNER LOCATIONS"],
				["_Randomize_Enemy_ENIGMA", "ENIGMA REACTION"],
				["_Randomize_Enemy_HP", "HP AMOUNTS"],
				["_Randomize_Enemy_Damage", "DAMAGE AMOUNTS"]]))


static func _named(setts: Dictionary, table: Array) -> Array:
	var out := []
	for t in table:
		if int(setts.get(t[0], 0)) > 0:
			out.append(t[1])
	return out


static func _lines(out: Array, x: int, y: int, lines: Array) -> int:
	for l in lines:
		y += LINE
		out.append(_line(x, y, l))
	return y


static func _right(out: Array, setts: Dictionary, phase: int) -> void:
	var y := 8 + LINE + PAD + LINE
	out.append(_title(XC2, y, "_VARIOUS RANDO_"))
	y = _lines(out, XL2, y, _named(setts, [["_Randomize_Level_Cost", "LEVEL COSTS"],
		["_Randomize_XP", "XP AMOUNTS"], ["_Randomize_Palette", "COLORS"],
		["_Randomize_Dungeon_Tileset_", "DUNGEON TILESETS"]]))

	y += PAD + 3 + LINE
	out.append(_title(XC2, y, "_REQUIREMENTS_"))
	y += LINE + 4
	out.append(RandoUI.spr(XL2 + 4, y + 4, "spr_Crystal_1a", RandoUI.FLASH[phase]))
	out.append(_game(XL2 + 8, y, "*"))
	out.append(_game(XL2 + 16, y, str(int(setts.get("_Crystal_Required_Count",
		FileSelectRando.CRYSTAL_COUNT)))))
	out.append_array(RandoUI.kakusu(XL2 + 40, y + 1))
	out.append(_game(XL2 + 49, y, "*"))
	out.append(_game(XL2 + 57, y, str(int(setts.get("_Kakusu_Required_Count",
		FileSelectRando.KAKUSU_COUNT)))))

	y += PAD + 2 + LINE + 2
	out.append(_title(XC2, y, "_START SETTINGS_"))
	y += LINE + 2
	out.append(_line(XL2, y, "QUEST:"))
	out.append(_game(XL2 + 6 * 6 + 4, y, str(int(setts.get("_File_Start_Quest", 0)))))
	y += LINE + 3
	out.append(_line(XL2, y, "LEVELS:"))
	var x := XL2 + 7 * 6 + 4
	for l in [["spr_Menu_Sword_icon_1a", "Attack"], ["spr_menu_bottle_icon", "Magic"],
			["spr_Menu_Heart_icon_1a", "Life"]]:
		var n := str(int(setts.get("_File_Start_Level_" + l[1], 0)))
		out.append(RandoUI.spr(x + 4, y + 4, l[0], RandoUI.MENU1))
		out.append(_game(x + 8, y, n))
		x += 8 + n.length() * 8 + 4

	y += LINE + PAD + 4
	out.append(_line(XL2, y, "ITEMS:"))
	y += LINE + 8 + 1
	_start_items(out, setts, y)
	y += 0x13
	_containers(out, setts, y)
	# GM has START SPELLS here, but nothing ever writes the setting it reads
	# (`_File_Start_Spells`), so it never shows.
	y += LINE + LINE + LINE + PAD - 1
	out.append(_line(XL2, y, "START SKILLS:"))
	x = XL2 + 13 * 6 + 2 + (RandoUI.PC_W >> 1)
	for k in [["_File_Start_STABDOWN", RandoUI.POSE_STAB_DOWN],
			["_File_Start_STABUP", RandoUI.POSE_STAB_UP]]:
		out.append(RandoUI.link(x, y + 3, k[1],
			RandoUI.PC1 if int(setts.get(k[0], 0)) > 0 else RandoUI.DARK0))
		x += RandoUI.PC_W + 6


## The items the file starts with, the ones it does not have in grey.
static func _start_items(out: Array, setts: Dictionary, y: int) -> void:
	var bits := int(setts.get("_File_Start_Items", 0))
	var x := XL2
	for i in FileSelectRando.ITEM_DOLLS:
		var key: String = FileSelectRando.START_ITEMS[i][0]
		if key.ends_with("_SWORD") or key.ends_with("_FEATHER"):
			x -= 1
		out.append(RandoUI.spr(x + 4, y, FileSelectRando.START_ITEMS[i][1],
			RandoUI.ORG if bits & FileSelectRando.start_item_bit(i) else RandoUI.DARK0))
		x += 8 + 2 + (0 if key.ends_with("_MAP1") else 2)


static func _containers(out: Array, setts: Dictionary, y: int) -> void:
	var hp := int(setts.get("_File_Start_Container_HP", FileSelectRando.CONT_MIN))
	var mp := int(setts.get("_File_Start_Container_MP", FileSelectRando.CONT_MIN))
	var dolls := 0 if int(setts.get(HardMode.SETTING, 0)) == 1 else int(setts.get("_File_Start_Dolls", 0))
	var x := XL2
	out.append(RandoUI.spr(x + 8, y, "spr_Item_Heart_container_1d",
		RandoUI.RED if hp > FileSelectRando.CONT_MIN else RandoUI.DARK0))
	x += 16 + 1
	out.append(_game(x, y - 2, "*"))
	out.append(_game(x + 4 + 8 - 4, y - 2, str(hp)))
	x += 4 + 8 + 9
	out.append(RandoUI.spr(x + 8, y, "spr_Item_Magic_container_1d",
		RandoUI.ORG if mp > FileSelectRando.CONT_MIN else RandoUI.DARK0))
	x += 16 - 1
	out.append(_game(x, y - 2, "*"))
	out.append(_game(x + 4 + 8 - 4, y - 2, str(mp)))
	x += 4 + 8 + 11
	out.append(RandoUI.spr(x + 4, y, "spr_Item_LifeDoll_1b",
		RandoUI.PC1 if dolls > 0 else RandoUI.DARK0))
	x += 8 + 1
	out.append(_game(x, y - 2, "*"))
	out.append(_game(x + 8 + 4 - 4, y - 2, str(dolls)))
