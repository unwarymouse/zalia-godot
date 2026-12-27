extends "base.gd"
## Challenge_SwitchB ver 3 (_MazIs_B5): the door 00 is authored shut. While both floor switches are down it is open
## (Challenge_SwitchB_update.gml, STATE_CHANGING2: Exit.open = complete), and Link can go through.
func door() -> Dictionary:
	return m._find_exit("_MazIs_B5", "_MazIs_B500")


func switches(down: Array) -> void:
	var all := in_group("plates")
	for i in all.size():
		all[i].complete = down[i]              # pins it down; the first one has the block of the room on it anyway
	step(m, 120)


## Link in front of the door, then Up
func knock() -> void:
	var r: Rect2i = m.exit_rect(door())
	m.player.place_at(r.position.x >> 3, r.end.y >> 3)
	step(m, 30)
	step(m, 2, GameInput.U)
	settle(m)


func run() -> void:
	m = boot_main()
	Player.debug_invincible = true
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "HERO    ", 1, {}, {})
	SaveGame.load_save()
	enter(m, "_MazIs_B5", "_MazIs_B520")
	settle(m)
	eq("SWD", "switches in the room", in_group("plates").size(), 2)
	eq("SWD", "at first the door is shut", m._exit_open_live(door()), false)
	knock()
	eq("SWD", "nobody goes through a shut door", m.current_room, "_MazIs_B5")
	switches([true, false])
	eq("SWD", "one switch down: shut", m._exit_open_live(door()), false)
	switches([true, true])
	eq("SWD", "both down: open", m._exit_open_live(door()), true)
	switches([true, false])
	eq("SWD", "one let go: shut again", m._exit_open_live(door()), false)
	switches([true, true])
	knock()
	eq("SWD", "both down: Link goes through", m.current_room, "_MazIs_B8")
	enter(m, "_MazIs_B5", "_MazIs_B520")
	settle(m)
	eq("SWD", "the next visit: shut", m._exit_open_live(door()), false)
	m.free()
