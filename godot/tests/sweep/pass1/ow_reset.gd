extends "base.gd"
## C012, C058: the overworld at the start of a run and at each entry.
func run() -> void:
	var m := boot_main()
	SaveGame.quests["_Quest_Started"] = true
	enter(m, "_WestA_0")
	overworld(m, Vector2i(63, 91))
	step(m, 5)
	# C012. g_Room_Start.gml:431 (_C1: room A, from FILE or CONTINUE) and :464-470: River_Devil_State = 1 again.
	var o = m.ow_player
	o._flute_load_db()
	var rd := int(OWPlayer._flute_db.river_devils[0].owrc)
	OWPlayer._rd_state[rd] = 0
	OWPlayer._nk_open = true
	m.start_run_at("_WestA_0000")
	settle(m)
	m._travel_to_ow({})
	step(m, 5)
	eq("C012", "the River Devil is back after a new run from the North Palace", int(OWPlayer._rd_state.get(rd, 1)), 1)
	eq("C012", "New Kasuto is hidden again", OWPlayer._nk_open, false)   # :447-463 _Open <- _Open_Default
	# C058. Overworld_Room_Start.gml:29: Warp_destination_num = 0; Overworld_Step.gml:230-235: the first press
	# steps to 1, the first row of the list (_Rauru), if that town is qualified.
	for t in ["_Rauru", "_Ruto", "_Saria"]:
		SaveGame.set_quest("_Warp_Qualified" + t)
	m._travel_from_ow("_WestA_0", "_WestA_010")
	settle(m)
	m._travel_to_ow({})
	step(m, 5)
	m.ow_player._warp_cycle_destination()
	eq("C058", "the first town the flute offers", OWPlayer._warp_dests[m.ow_player.warp_destination_num - 1][0], "_Rauru")
