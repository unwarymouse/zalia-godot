extends "base.gd"
## C002. quest_is_complete.gml:49-57: `case 1: return 1` for the New Kasuto container quest;
## init_mod_control_props.gml:84-85 leaves the switch at 1 (last write). So no magic container is asked.
func run() -> void:
	var m := boot_main()
	Player.cont_pieces_mp = 4 * Player.CONT_PIECE_PER
	enter(m, "_TownA_12")
	settle(m)
	var it = null
	for n in m.find_children("*", "", true, false):
		if n is NPC and n.quest_id == "_NewKasuto_Container":
			it = n
	if eq("C002", "the wise man's daughter stands in _TownA_12", it != null, true):
		eq("C002", "she opens with 4 of 9 magic containers", it._quest_complete(), true)
