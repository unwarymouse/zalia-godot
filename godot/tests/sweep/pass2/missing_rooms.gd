extends "base.gd"
## OWN_ERRORS
## Q16. Four exits name a room that does not exist in the original either (rm_data_init_MazIs_A.gml:298, :314,
## rm_data_init_Town_A.gml:1289, :1303). g_Room_Start.gml:686-709 finds no Exit there, sets f.reen = "_WestA_0000" and goes to
## that room: Link stands in the North Palace.
func run() -> void:
	m = boot_main()
	Player.debug_invincible = true
	var rooms: Dictionary = m.spawn_db.rooms
	var found := []
	for r in rooms:
		for e in rooms[r].get("exits", []):
			var g = e.get("goto")
			if g != null and str(g) != "OW" and not str(g).begins_with("_OvrwA") and not rooms.has(m._dest_room(str(g))):
				found.append([r, str(e.name)])
	eq("Q16", "exits without a room", found.size(), 4)
	for c in found:
		enter(m, c[0])
		settle(m)
		m._travel(m._find_exit(c[0], c[1]))
		step(m, 200)
		eq("Q16", "%s leads to" % c[1], m.current_room, "_WestA_00")
		eq("Q16", "%s: the change is over" % c[1], [m._change_timer, m._leaving.is_valid()], [0, false])
	eq("Q16", "script errors", errs.take(), [])
	m.free()
