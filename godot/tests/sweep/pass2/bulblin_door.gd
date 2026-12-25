extends "base.gd"
## Q09. Exit_construct.gml:43-73 reads each exit's `_Open` afresh at every room start. Bulblin's doors that are open get a
## leaf when Link comes without the MASK (:68-73); the wise man's door _TownB_200 is authored shut and gets none. What NPC_5
## did with her door in an earlier visit or an earlier game must not show.
func leaves() -> int:
	var n := 0
	for c in m.get_children():
		if c is Sprite2D and str(c.get_meta("dbg_name", "")).begins_with("door-leaf") and not c.is_queued_for_deletion():
			n += 1
	return n


func door() -> Dictionary:
	return m._find_exit("_TownB_2", "_TownB_200")


func run() -> void:
	m = boot_main()
	Player.debug_invincible = true
	Player.items = 0
	enter(m, "_TownB_2", "", true)
	settle(m)
	eq("Q09", "no MASK, fresh program: leaves", leaves(), 1)
	var shut: Array = m.closed_exits.keys()
	Player.items = 512                              # the MASK
	enter(m, "_TownB_2")
	settle(m)
	var her: NPC = null
	for c in in_group("enemies"):
		if c is NPC and c.obj_name == "NPC_5":
			her = c
	eq("Q09", "setup: with the MASK the wise man's daughter is there", her != null, true)
	eq("Q09", "her door is shut at first", m._exit_open_live(door()), false)
	her.door_counter = 1                            # after her talk
	var n := 0
	while not m._exit_open_live(door()) and n < 300:
		step(m)
		n += 1
	eq("Q09", "it opens when she holds it", m._exit_open_live(door()), true)
	note("open after %d frames" % n)
	# he goes through or the run ends while it is open; then a file without the MASK
	Player.items = 0
	enter(m, "_TownB_2", "", true)
	settle(m)
	eq("Q09", "no MASK, a later game: leaves", leaves(), 1)
	eq("Q09", "no MASK, a later game: shut doors", m.closed_exits.keys(), shut)
	# and with the MASK it closes again by itself within the visit
	Player.items = 512
	enter(m, "_TownB_2")
	settle(m)
	eq("Q09", "with the MASK again: shut", m._exit_open_live(door()), false)
	for c in in_group("enemies"):
		if c is NPC and c.obj_name == "NPC_5":
			her = c
	her.door_counter = 1
	n = 0
	while not m._exit_open_live(door()) and n < 300:
		step(m)
		n += 1
	for i in 600:
		step(m)
	eq("Q09", "she shuts it again", m._exit_open_live(door()), false)
	m.free()
