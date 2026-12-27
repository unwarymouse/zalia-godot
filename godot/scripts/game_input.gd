class_name GameInput
## NES-pad input abstraction, mirroring ZALiA's Input object
## (Input_Create: R=1 L=2 D=4 U=8 B=64 A=128; heldH = held & 3).
## Keyboard (FIXED, GM parity — only the gamepad is remappable): arrows =
## d-pad, X = jump (A), Z = attack (B), Enter = pause, C = magic/cast.
## Gamepad (OPTIONS PARITY Phase B): GM defaults from Input_Create.gml:61-70 —
## DPad = dirs (gp 32781-84), Face1/bottom = jump (32769), Face3/left = attack
## (32771), Start = pause (32778), Select = magic (32777). Remapped via the
## options EDIT CONTROLS page (OptionsMenu_InputConfig_update.gml semantics);
## bindings persist in preferences.json `_Input_Preferences`.
## Call poll() once per tick BEFORE player.tick().

const R := 1
const L := 2
const D := 4
const U := 8
const B := 64
const A := 128

static var held := 0
static var pressed := 0
static var released := 0
static var jump_held := false
static var jump_pressed := false
static var jump_released := false
static var attack_held := false
static var attack_pressed := false

static var _prev := 0
static var held_prev := 0    # Input.heldPrev: `held` one frame ago
static var gui_timer1 := 0   # g.gui_timer1 / g.gui_timer2, shared by the menus
static var gui_timer2 := 0
static var force_held := 0   # test hook: overrides keyboard when nonzero

# Pause/menu button (Enter / gamepad Start). Not a NES pad bit — GM's Input
# has a separate Pause channel (FileSelect_Step:9 maps start=Pause).
static var pause_pressed := false
static var _pause_prev := false

## Input.Magic_pressed / Magic_held: T, or Select on the pad
static var magic_pressed := false
static var magic_held := false
static var _magic_prev := false

## Input.Other1 / Other2 _pressed; by default the pad's B and Y
static var other1_pressed := false
static var other2_pressed := false
static var _o1_prev := false
static var _o2_prev := false

## keyboard_check_pressed for the keys the menus read themselves
const _MENU_KEYS := [KEY_ESCAPE, KEY_BACKSPACE, KEY_SPACE, KEY_ENTER, KEY_O, KEY_F, KEY_G]
static var _keys_down := {}
static var keys_pressed := {}

static func poll_keys() -> void:
	keys_pressed.clear()
	for k in _MENU_KEYS:
		var down := Input.is_physical_key_pressed(k)
		if down and not _keys_down.get(k, false):
			keys_pressed[k] = true
		_keys_down[k] = down


static func key_pressed(k: Key) -> bool:
	return keys_pressed.has(k)


## The triggers count as buttons (gp_shoulderlb / rb) from a tenth of their way
## (gamepad_set_button_threshold 0.1, Input_System.gml:15).
const PAD_LT := 100
const PAD_RT := 101

## The one pad that is read, -1 = none: the first to come while there is none. When it goes,
## a pad that was there already does not take over by itself (Input_System.gml:7-11, 40-47), only by take_over().
static var gamepad_slot := -1
static var _pads: Array = []


static var force_pads: Array = []              # test hook: these count as connected


static func pads() -> Array:
	return force_pads if not force_pads.is_empty() else Input.get_connected_joypads()


## `now`: the pads connected at this moment.
static func update_gamepad_slot(now: Array) -> void:
	if gamepad_slot in _pads and not gamepad_slot in now:
		gamepad_slot = -1
	for dev in now:
		if gamepad_slot == -1 and not dev in _pads:
			gamepad_slot = dev
	_pads = now


## The port's own (user, 2026-12-25): a pad on which a button is pressed takes over if nothing is held on the one that is
## read. The original stays with the first, and an adapter with two sockets shows an empty one as a pad of its own.
static func take_over(now: Array) -> void:
	if _pressed_lately(gamepad_slot):
		return
	for dev in now:
		if dev != gamepad_slot and _pressed_lately(dev):
			gamepad_slot = dev
			return


## A button counts there for two seconds after it went down, and not at all if the first look at its pad found it down:
## the switch of a throttle, or a button that is stuck, stays down for good and must not keep the pad in the hands out.
const PRESS_COUNTS := 120                      # looks, one a frame
static var _looks := 0
static var _down_since := {}                   # pad -> {button: the look that found it down}


static func _look(now: Array) -> void:
	_looks += 1
	for dev in now:
		var was: Dictionary = _down_since.get(dev, {})
		var first := _looks if _down_since.has(dev) else _looks - PRESS_COUNTS
		var down := {}
		for b in BUTTONS:
			if Input.is_joy_button_pressed(dev, b):
				down[b] = was.get(b, first)
		_down_since[dev] = down


static func _pressed_lately(dev: int) -> bool:
	return _down_since.get(dev, {}).values().any(func(since: int) -> bool: return _looks - since < PRESS_COUNTS)


## Buttons only: the triggers of some pads never come to rest.
static func _any_button(dev: int) -> bool:
	return dev >= 0 and range(BUTTONS).any(func(b: int) -> bool: return Input.is_joy_button_pressed(dev, b))


## The row CONTROLLER SLOT: this pad is read as long as it is there, whatever is pressed on others; -1 = AUTO
static var slot_wanted := -1
## On the page EDIT CONTROLS all pads steer: who chooses a slot must not lose the pad in their hands.
static var every_pad := false


static func choose_pad(now: Array) -> void:
	update_gamepad_slot(now)
	_look(now)
	if slot_wanted in now:
		gamepad_slot = slot_wanted
	else:
		take_over(now)


## The pads on which a button is held, for AUTODETECT
static func pads_pressed(now: Array) -> Array:
	return now.filter(_any_button)


static func pad_down(btn: int) -> bool:
	var now := pads()
	update_gamepad_slot(now)
	if every_pad:
		return now.any(pad_held.bind(btn))
	return pad_held(gamepad_slot, btn)


static func pad_held(dev: int, btn: int) -> bool:
	if dev == -1:                              # Input_update1.gml: all GP_ values stay 0
		return false
	if btn == PAD_LT or btn == PAD_RT:
		var ax := JOY_AXIS_TRIGGER_LEFT if btn == PAD_LT else JOY_AXIS_TRIGGER_RIGHT
		return Input.get_joy_axis(dev, ax) > 0.1
	return Input.is_joy_button_pressed(dev, btn)


## Input.GP_Other<n>_held
static func other_held(n: int) -> bool:
	return pad_down(gp["other%d" % n])


## The pad's buttons by use (Input_Create.gml:61-74). The six "other" ones have no row
## on the controls page, but trade places with a row that takes their button.
const GP_DEFAULTS := {
	"right": JOY_BUTTON_DPAD_RIGHT, "left": JOY_BUTTON_DPAD_LEFT,
	"down": JOY_BUTTON_DPAD_DOWN, "up": JOY_BUTTON_DPAD_UP,
	"jump": JOY_BUTTON_A, "attack": JOY_BUTTON_X,
	"pause": JOY_BUTTON_START, "magic": JOY_BUTTON_BACK,
	"other1": JOY_BUTTON_B, "other2": JOY_BUTTON_Y,
	"other3": JOY_BUTTON_LEFT_SHOULDER, "other4": JOY_BUTTON_RIGHT_SHOULDER,
	"other5": PAD_LT, "other6": PAD_RT,
}
static var gp := GP_DEFAULTS.duplicate()

## Buttons_dm "_Name" (Input_Create.gml:205-218), in the order in which the controls page
## looks at them (OptionsMenu_InputConfig_update.gml:67-122)
const GP_NAMES := {
	JOY_BUTTON_DPAD_RIGHT: "DPAD RIGHT", JOY_BUTTON_DPAD_LEFT: "DPAD LEFT",
	JOY_BUTTON_DPAD_DOWN: "DPAD DOWN", JOY_BUTTON_DPAD_UP: "DPAD UP",
	JOY_BUTTON_A: "FACE1", JOY_BUTTON_B: "FACE2", JOY_BUTTON_X: "FACE3", JOY_BUTTON_Y: "FACE4",
	JOY_BUTTON_BACK: "SELECT", JOY_BUTTON_START: "START",
	JOY_BUTTON_LEFT_SHOULDER: "BUMP LEFT", JOY_BUTTON_RIGHT_SHOULDER: "BUMP RIGHT",
	PAD_LT: "TRIG LEFT", PAD_RT: "TRIG RIGHT",
}
## A pad that the engine does not know sends its buttons by number, and some of them have no name above.
const BUTTONS := 32


static func gp_buttons() -> Array:
	return GP_NAMES.keys() + range(BUTTONS).filter(func(b: int) -> bool: return not GP_NAMES.has(b))


static func gp_name(btn: int) -> String:
	return GP_NAMES.get(btn, "BUTTON %d" % (btn + 1))


## Input_update2a.gml:9-16. The keyboard cannot be remapped.
const KEYS := {
	"right": [KEY_D, KEY_RIGHT], "left": [KEY_A, KEY_LEFT],
	"down": [KEY_S, KEY_DOWN], "up": [KEY_W, KEY_UP],
	"pause": [KEY_ENTER], "magic": [KEY_T], "attack": [KEY_CTRL], "jump": [KEY_SPACE],
}


static func _key_down(slot: String) -> bool:
	for k in KEYS[slot]:
		if Input.is_physical_key_pressed(k):
			return true
	# Ctrl with an arrow key changes the desktop on a Mac, so X attacks there too
	return slot == "attack" and OS.has_feature("macos") and Input.is_physical_key_pressed(KEY_X)


static func _gp_down(slot: String) -> bool:
	return pad_down(gp[slot])


static func _poll_pause() -> void:
	var down := _key_down("pause") or _gp_down("pause")
	pause_pressed = down and not _pause_prev
	_pause_prev = down


static func _poll_magic() -> void:
	magic_held = _key_down("magic") or _gp_down("magic")
	magic_pressed = magic_held and not _magic_prev
	_magic_prev = magic_held


## gui_tmr_cursor_v.gml / gui_tmr_cursor_h.gml: the held directions on the frames a
## cursor steps: at once when they change, 16 frames later, then every 7.
static func cursor_v() -> int:
	var h := held & (D | U)
	if h == 0:
		return 0
	var changed := h != (held_prev & (D | U))
	if not changed:
		gui_timer1 -= 1
	if changed or gui_timer1 == 0:
		gui_timer1 = 16 if changed else 7
		return h
	return 0


static func cursor_h() -> int:
	var h := held & (R | L)
	if h == 0:
		return 0
	var changed := h != (held_prev & (R | L))
	if not changed:
		gui_timer2 -= 1
	if changed or gui_timer2 == 0:
		gui_timer2 = 16 if changed else 7
		return h
	return 0


static func poll() -> void:
	choose_pad(pads())
	held_prev = held
	_poll_pause()
	_poll_magic()
	var o1 := other_held(1)
	var o2 := other_held(2)
	other1_pressed = o1 and not _o1_prev
	other2_pressed = o2 and not _o2_prev
	_o1_prev = o1
	_o2_prev = o2
	if force_held != 0:
		pressed = force_held & ~_prev
		released = _prev & ~force_held
		held = force_held
		_prev = force_held
		jump_held = (held & A) != 0
		jump_pressed = (pressed & A) != 0
		attack_held = (held & B) != 0
		attack_pressed = (pressed & B) != 0
		return
	var h := 0
	if _key_down("right") or _gp_down("right"):
		h |= R
	if _key_down("left") or _gp_down("left"):
		h |= L
	if _key_down("down") or _gp_down("down"):
		h |= D
	if _key_down("up") or _gp_down("up"):
		h |= U
	if _key_down("attack") or _gp_down("attack"):
		h |= B
	if _key_down("jump") or _gp_down("jump"):
		h |= A
	pressed = h & ~_prev
	released = _prev & ~h
	held = h
	_prev = h
	jump_held = (held & A) != 0
	jump_pressed = (pressed & A) != 0
	jump_released = (released & A) != 0
	attack_held = (held & B) != 0
	attack_pressed = (pressed & B) != 0


## EDIT CONTROLS remap (OptionsMenu_InputConfig_update.gml:151-226 swap
## semantics): bind `btn` to `slot`; if another slot held `btn`, it receives
## the edited slot's old button. Returns false when btn == the current binding
## (GM: no-op, BACK sound).
static func gp_bind(slot: String, btn: int) -> bool:
	if gp[slot] == btn:
		return false
	for other in gp:
		if other != slot and gp[other] == btn:
			gp[other] = gp[slot]
			break
	gp[slot] = btn
	return true


static func gp_set_defaults() -> void:
	gp = GP_DEFAULTS.duplicate()
	slot_wanted = -1


## Prefs plumbing (`_Input_Preferences`, save_game_pref.gml:31).
static func gp_to_prefs() -> Dictionary:
	return gp.duplicate()


static func gp_from_prefs(d) -> void:
	if not (d is Dictionary):
		return
	for slot in GP_DEFAULTS:
		if d.has(slot):
			gp[slot] = int(d[slot])
