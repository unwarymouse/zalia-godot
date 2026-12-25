extends "base.gd"
## C047 C048 C049 C098
func cell(maps: Dictionary, d: String, room: String, page: int) -> int:
	for t in maps[d].tiles:
		if t.room == room and int(t.page) == page and not t.has("elev"):
			return int(t.tsrc)
	return 255


func run() -> void:
	var m := boot_main()
	var maps: Dictionary = SceneLoader.load_json("res://data/dungeon_maps.json")
	# C047. RoomData_Create.gml:270 MAP_TSRC_BLANK = 255 (no picture); a cell left out counts as blank here.
	eq("C047", "_PalcD_E page 0 is blank", cell(maps, "4", "_PalcD_E", 0), 255)       # Palc_D.gml:348
	eq("C047", "_PalcD_E page 1", cell(maps, "4", "_PalcD_E", 1), 53)                 # :349
	eq("C047", "_PalcF_1E page 0 is blank", cell(maps, "6", "_PalcF_1E", 0), 255)     # Palc_F.gml:737
	eq("C047", "_PalcF_1E page 4", cell(maps, "6", "_PalcF_1E", 4), 66)               # :741
	# C048. rm_data_init_East_A.gml:1666-1668: _EastA_63 has PAL_NPC_SET1.
	eq("C048", "colours of the people of _EastA_63",
		Palette.mob_set_for("_EastA_63", "EastA", false) == Palette.NPC_SET1, true)
	# C049. rm_data_init_Town_A.gml:1382-1392: x0 256, rm_w_ 256: 256 - 70 - 32 - 56 = 98; 256 -+ 98 - 8.
	var xs: Array = []
	for s in rows_of(m, "_TownA_B2"):
		if s.obj == "NPC_0":
			xs.append(int(s.x))
	xs.sort()
	eq("C049", "signs of _TownA_B2", str(xs), str([150, 346]))
	# C098. init_data_dialogue.gml:667-716: `switch (13)`: case 13 writes the text and no _Hint.
	eq("C098", "dialogue 01_0A_A is no hint", "01_0A_A" in
		SceneLoader.load_json("res://data/rando_hints.json").vanilla_hint_marks, false)
