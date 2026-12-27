extends "base.gd"
## Several gamepads: the first one steers, as in the original (Input_System.gml:7-11, 40-47), until a button is pressed on
## another while nothing is held on the first. An adapter with two sockets shows an empty one as a pad of its own.


func pad_button(dev: int, button: JoyButton, down := true) -> void:
	var e := InputEventJoypadButton.new()
	e.device = dev
	e.button_index = button
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## One look at the pads, as GameInput.poll does it with those that are connected
func slot(now: Array) -> int:
	GameInput.choose_pad(now)
	return GameInput.gamepad_slot


func run() -> void:
	on_phones()
	slot([])
	eq("PAD", "the first one steers", slot([0, 1]), 0)
	pad_button(1, JOY_BUTTON_A)
	eq("PAD", "a button on the second: that one steers, and the press counts", [slot([0, 1]), GameInput.pad_held(1, JOY_BUTTON_A)], [1, true])
	pad_button(0, JOY_BUTTON_X)
	eq("PAD", "not away from one on which something is held", slot([0, 1]), 1)
	pad_button(1, JOY_BUTTON_A, false)
	eq("PAD", "... but once it is let go", slot([0, 1]), 0)
	pad_button(0, JOY_BUTTON_X, false)
	eq("PAD", "nothing pressed: it stays", slot([0, 1]), 0)
	pad_button(1, JOY_BUTTON_GUIDE)
	eq("PAD", "any button will do, also one that the game does not use", slot([0, 1]), 1)
	pad_button(1, JOY_BUTTON_GUIDE, false)
	eq("PAD", "the one that steers goes: none, as in the original", slot([0]), -1)
	pad_button(0, JOY_BUTTON_DPAD_LEFT)
	eq("PAD", "... until something is pressed on the one that is left", slot([0]), 0)
	pad_button(0, JOY_BUTTON_DPAD_LEFT, false)
	var e := InputEventJoypadMotion.new()
	e.device = 0
	e.axis = JOY_AXIS_TRIGGER_LEFT
	e.axis_value = 0.5                         # a trigger that never comes to rest, as some pads report it
	Input.parse_input_event(e)
	pad_button(1, JOY_BUTTON_START)
	eq("PAD", "a trigger that does not come to rest does not keep the others out", slot([0, 1]), 1)
	pad_button(1, JOY_BUTTON_START, false)
	slot([])
	eq("PAD", "all gone", GameInput.gamepad_slot, -1)
	always_down()
	chosen()
	page()


## A device with a button that never comes up (a throttle with a switch, a pad with a button that is stuck) beside the pad in
## the hands. 2, 3 and 4 have not been there before.
func always_down() -> void:
	pad_button(3, JOY_BUTTON_GUIDE)
	var seen := {}
	for i in 200:
		seen[slot([2, 3])] = true
	eq("G1-01", "down before the first look: nobody has pressed anything, the first one steers", seen.keys(), [2])
	slot([2, 3, 4])
	pad_button(4, JOY_BUTTON_GUIDE)
	eq("G1-01", "down just after it came: that cannot be told from a press", slot([2, 3, 4]), 4)
	for i in 200:                              # a press keeps the others out for 120 looks
		slot([2, 3, 4])
	eq("G1-01", "... it stays until something is pressed on another", GameInput.gamepad_slot, 4)
	GameInput.force_pads = [2, 3, 4]
	pad_button(2, JOY_BUTTON_A)
	GameInput.poll()
	eq("G1-01", "... and that press counts", [GameInput.gamepad_slot, GameInput.jump_pressed], [2, true])
	pad_button(2, JOY_BUTTON_A, false)
	seen = {}
	for i in 200:
		GameInput.poll()
		seen[GameInput.gamepad_slot] = true
	eq("G1-01", "... from then on it steers, also with nothing held", seen.keys(), [2])
	GameInput.force_pads = []
	pad_button(4, JOY_BUTTON_GUIDE, false)
	slot([2, 3, 4])
	pad_button(4, JOY_BUTTON_GUIDE)
	eq("G1-01", "let go and pressed again: a press", slot([2, 3, 4]), 4)
	pad_button(4, JOY_BUTTON_GUIDE, false)
	pad_button(3, JOY_BUTTON_GUIDE, false)
	slot([])


## The row CONTROLLER SLOT has a number
func chosen() -> void:
	GameInput.slot_wanted = 1
	eq("SLOT", "the second one, though it came later", slot([0, 1]), 1)
	pad_button(0, JOY_BUTTON_A)
	eq("SLOT", "presses on others do not count", slot([0, 1]), 1)
	eq("SLOT", "it is not there: as with AUTO, or nobody could steer", slot([0]), 0)
	pad_button(0, JOY_BUTTON_A, false)
	eq("SLOT", "it is back", slot([0, 1]), 1)
	GameInput.slot_wanted = -1
	slot([])


var o: OptionsMenu


func on_row(text: String) -> void:
	o.cursor = OptionsMenu.GP_LABELS.find(text)
	o.timer = 0


## Frames of the open menu, with what is held on the pads
func ticks(n := 1) -> void:
	for i in n:
		GameInput.poll()
		o.tick()


## A button pressed and let go again
func pad_tap(dev: int, button: JoyButton) -> void:
	pad_button(dev, button)
	ticks()
	pad_button(dev, button, false)
	ticks(12)


## Options, EDIT CONTROLS: two pads, the first one is an empty socket
func page() -> void:
	GameInput.force_pads = [0, 1]
	o = OptionsMenu.new()
	root.add_child(o)
	o.open()
	ticks(20)
	o._open_page(OptionsMenu.Page.CONTROLS)
	ticks(12)
	eq("PAGE", "the first row, and AUTODETECT just above SET DEFAULTS", [OptionsMenu.GP_LABELS[0], OptionsMenu.GP_LABELS.slice(-3)], ["CONTROLLER SLOT", ["AUTODETECT", "SET DEFAULTS", "BACK"]])
	eq("PAGE", "every row has its place in both lists", OptionsMenu.GP_SLOTS.size(), OptionsMenu.GP_LABELS.size())
	eq("PAGE", "AUTO, and which one that is", OptionsMenu.slot_text([0, 1]), "AUTO (1)")
	pad_tap(1, JOY_BUTTON_DPAD_RIGHT)
	eq("PAGE", "right: number 1", [GameInput.slot_wanted, OptionsMenu.slot_text([0, 1]).left(1)], [0, "1"])
	pad_tap(1, JOY_BUTTON_DPAD_RIGHT)
	eq("PAGE", "the pad in the hand still steers, though slot 1 was chosen", GameInput.slot_wanted, 1)
	pad_tap(1, JOY_BUTTON_DPAD_RIGHT)
	eq("PAGE", "one that is not there says so", OptionsMenu.slot_text([0, 1]), "3 (EMPTY)")
	for i in 2:
		pad_tap(1, JOY_BUTTON_DPAD_RIGHT)
	eq("PAGE", "round to AUTO", GameInput.slot_wanted, -1)
	pad_tap(1, JOY_BUTTON_DPAD_LEFT)
	eq("PAGE", "left: the last one", GameInput.slot_wanted, 3)
	on_row("AUTODETECT")
	pad_tap(1, JOY_BUTTON_A)
	eq("PAGE", "AUTODETECT waits, the press that began it does not count", [o._editing, GameInput.slot_wanted], [true, 3])
	pad_tap(1, JOY_BUTTON_X)
	eq("PAGE", "the pad on which something is pressed", [o._editing, GameInput.slot_wanted], [false, 1])
	OptionsMenu.load_prefs()
	eq("PAGE", "it is saved", GameInput.slot_wanted, 1)
	on_row("AUTODETECT")
	pad_tap(1, JOY_BUTTON_A)
	GameInput.keys_pressed[KEY_ESCAPE] = true
	o.tick()
	GameInput.keys_pressed.clear()
	ticks(12)
	eq("PAGE", "Escape: as before", [o._editing, GameInput.slot_wanted], [false, 1])
	on_row("ATTACK")
	pad_tap(1, JOY_BUTTON_A)
	pad_tap(1, JOY_BUTTON_GUIDE)
	eq("PAGE", "a button without a name can be used too", [GameInput.gp.attack, GameInput.gp_name(GameInput.gp.attack)], [JOY_BUTTON_GUIDE, "BUTTON 6"])
	pad_button(1, JOY_BUTTON_GUIDE)
	GameInput.poll()
	eq("PAGE", "... and attacks", GameInput.attack_pressed, true)
	pad_button(1, JOY_BUTTON_GUIDE, false)
	ticks()
	on_row("SET DEFAULTS")
	pad_tap(1, JOY_BUTTON_A)
	eq("PAGE", "SET DEFAULTS: the buttons and AUTO", [GameInput.gp == GameInput.GP_DEFAULTS, GameInput.slot_wanted], [true, -1])
	on_row("BACK")
	pad_tap(1, JOY_BUTTON_A)
	ticks()
	eq("PAGE", "on the other pages only one pad steers", [o.page, GameInput.every_pad], [OptionsMenu.Page.MAIN, false])
	o.free()
	GameInput.force_pads = []


## Select on a phone: Godot gives Android's KEYCODE_BUTTON_SELECT the number 4 (JoyButton BACK), whatever its table says. That it
## arrives was tried on the emulator with the Xbox 360 pad, the one looked for here. 15 is what the table has.
func on_phones() -> void:
	var guids := {}
	var odd := []
	for line in AndroidPads.lines():
		var p := line.split(",")
		guids[p[0]] = true
		var on := func(n: int) -> Array: return Array(p).filter(func(x: String) -> bool: return x.ends_with(":b%d" % n))
		if (p[0].length() != 32 or not p[0].is_valid_hex_number() or on.call(JOY_BUTTON_BACK) != ["back:b4"] or on.call(15) != ["back:b15"]
				or not "platform:Android" in p or p[-1] != ""):
			odd.append(line)
	eq("PHONE", "each line is of one pad and has Select, and nothing else, on 4 and 15", [odd, guids.size(), guids.has("4d6963726f736f667420582d426f7820")], [[], AndroidPads.lines().size(), true])
	eq("PHONE", "nothing of it on a computer", AndroidPads.mend(), 0)
