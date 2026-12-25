extends "base.gd"
## C004. g_Room_Start_1c.gml:12-25: a swapped room gets every class-b row of the scene it shows as it
## stands; the lift ElevA (object 196) is class b (g_Room_Start_1b: a Spawner/hazard, no Item, no Torch).
## `_PalcD_E` authors one at 384,160 (rm_data_init_Palc_D).
func run() -> void:
	var m := boot_main()
	SaveGame.file_settings["_Randomize_Scene"] = 1
	RandoData.overlay = {"_SceneRando_Scene_Randomized_PalcH_2": "_PalcD_E",
		"_SceneRando_Scene_Randomized_PalcH_3": "_PalcH_3"}
	eq("C004", "setup: the swap is on", RandoData.scene_swap("_PalcH_2"), "_PalcD_E")
	for rm in ["_PalcH_3", "_PalcH_2"]:
		enter(m, rm)
		step(m, 2)                 # not longer: without the lift Link falls on into the next room
		eq("C004", "setup: in %s" % rm, m.current_room, rm)
		eq("C004", "%s shown as %s has its lift" % [rm, RandoData.scene_swap(rm)],
			in_group("elevators").size(), 1)
	# :35 a class-d host row (the spawner SpMoA) takes the place of the first class-d row of the source
	var sp := 0
	for r in m.scene_merge_type([{"id": 126, "_ai": 1, "_sdk": "h", "x": 0, "y": 0}],
			[{"id": 55, "_ai": 1, "_sdk": "s", "x": 304, "y": 96}], "h", "s",
			RandoGen.scene_db().get("class_b", []), RandoGen.scene_db().get("class_d", [])):
		sp += int(r.x == 304 and int(r.id) == 126)
	eq("C004", "a spawner of the host room stands at the source's place", sp, 1)
