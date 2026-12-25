extends "base.gd"
## Q17. The developer keys act once for one press (Input_GameTesting.gml:16-90 uses keyboard_check_pressed); a key held
## down sends repeats, which must do nothing.
func run() -> void:
	m = boot_main()
	enter(m, "_WestA_11")
	settle(m)
	DevFlags.state = true
	Player.keys_by_dungeon = {}
	var bots := in_group("enemies").size()
	for k in [KEY_B, KEY_L]:
		var n0 := in_group("enemies").size()
		for i in 8:
			var e := InputEventKey.new()
			e.keycode = k
			e.physical_keycode = k
			e.pressed = true
			e.echo = i > 0
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			await process_frame
		key(k, false)
		eq("Q17", "%s held: new objects" % OS.get_keycode_string(k), in_group("enemies").size() - n0, 1)
	m.free()
