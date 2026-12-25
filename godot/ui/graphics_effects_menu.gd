class_name GeeMenu
extends Control
## The GraphicsEffectsEditor menu (GM object 311, gui_state_GEE) —
## GEE_SHADER_PAGE_PLAN G3. Sources: GraphicsEffectsEditor_Create/_Step/
## _update_Main/_update_{Brightness,Saturation,Scanlines,Bloom,Blur}/
## _update_backout/_reset_cursors/_Draw_GUI (extracted/code).
##
## An ACCORDION over the live game image (no window chrome — text over
## transparency, Draw_GUI.gml:7-9): the MAIN list, with the open effect's
## sub-rows drawn inline, indented, beneath their parent row. The SIM is
## FROZEN while open — gui_state_GEE is NOT in g_Step's _GUI_CONDITION
## (g_Step.gml:76), so update_game_timers/g_Step_A2 never run; MenuDirector's
## default sim_frozen() covers it. (SUPERSEDES the plan's "sim not frozen"
## note — the GEE scripts don't freeze anything, the frame spine does.)
##
## Close quirk (update_backout.gml): backing out of MAIN goes to
## gui_state_NONE — straight to gameplay, NOT back to the OptionsMenu
## (gui_state_at_sess_start is written but never read). Preserved verbatim.
##
## Input (Step.gml:24-36): confirm1 = Pause|Jump; confirm2 = confirm1|Right; backout =
## the pad's B, Escape or Backspace. The pad's triggers (Other5 / Other6) held give the
## large and the medium step.

enum Focus { MAIN, BRIGHT, SAT, SCAN, BLOOM, BLUR }

const DUR0 := 4                  # DURATION0 (Create.gml:569) — per action
const DUR1 := 8                  # DURATION1 (:570) — page change / open
const XL0 := 16.0                # main column x (Create.gml:51)
const XL1 := 28.0                # sub indent = XL0 + 2 chars (:52, Font1_W 6)
const YT0 := 40.0                # top y (:54)
const PITCH := 12.0              # char_h 6 + LEADING1 6 (:35)
## Values_XR = max label right-edge across all grids + 32 + 8
## (Create.gml:553-554): "RESTORE ALL DEFAULTS" at XL0 -> 16 + 20*6 + 40.
const VALUES_XR := 176.0
const C_BRIGHT := Color("#FCFCFC")   # PI_MENU1 = PI_GUI1
const C_DIM := Color("#BCBCBC")      # PI_DARK1 = PI_GUI2

## MAIN rows (Create.gml:66-101, labels verbatim; order = grid order).
const MAIN_IDS := ["enable", "detail", "brightness", "saturation",
	"scanlines", "bloom", "blur", "default", "close"]
const MAIN_LABELS := ["EFFECTS STATE", "DETAIL", "BRIGHTNESS", "SATURATION",
	"SCANLINES", "BLOOM", "BLUR", "RESTORE ALL DEFAULTS", "CLOSE"]
const MAIN_ENABLE := 0
const MAIN_DETAIL := 1
const MAIN_DEFAULT := 7
const MAIN_CLOSE := 8

## Per-effect sub-pages: state key + value rows (label, param key, min, max,
## steps [small, medium, large]) — GraphicsEffectsEditor_Create.gml +
## update_* step switches. Scanlines: DIRECTION INVERTED (update_Scanlines
## .gml:52 `_DIR = -sign_(pressed_right)`) and the DISPLAYED value, once changed,
## mirrored about the midpoint (:69-72, = (min+max) - value).
const EFFECTS := {
	Focus.BRIGHT: {"main_row": 2, "state": "_Brightness_State", "vals": [
		["EDIT", "_BrightnessA", -1.0, 1.0, [0.01, 0.05, 0.1]]]},
	Focus.SAT: {"main_row": 3, "state": "_Saturation_State", "vals": [
		["EDIT", "_SaturationA", -1.0, 1.0, [0.001, 0.005, 0.01]]]},
	Focus.SCAN: {"main_row": 4, "state": "_Scanlines_State", "invert": true,
		"vals": [["EDIT", "_ScanlinesA", 0.0, 1.0, [0.005, 0.01, 0.05]]]},
	Focus.BLOOM: {"main_row": 5, "state": "_Bloom_State", "vals": [
		["A", "_BloomA", 0.0, 1.0, [0.0005, 0.002, 0.005]],
		["B", "_BloomB", 0.0, 1.0, [0.001, 0.005, 0.01]],
		["C", "_BloomC", 0.0, 1.0, [0.001, 0.005, 0.01]],
		["D", "_BloomD", 0.0, 1.0, [0.001, 0.005, 0.01]],
		["E", "_BloomE", 0.0, 1.0, [0.01, 0.05, 0.1]],
		["F", "_BloomF", 0.0, 1.0, [0.01, 0.05, 0.1]],
		["G", "_BloomG", 0.0, 1.0, [0.01, 0.05, 0.1]]]},
	Focus.BLUR: {"main_row": 6, "state": "_Blur_State", "vals": [
		["EDIT", "_BlurA", 0.0, 1.0, [0.01, 0.05, 0.1]]]},
}

var mn: Node = null              # Main (for GeeEffects.apply)
var focus: int = Focus.MAIN
var main_cursor := 0
var sub_cursor := {}             # Focus -> cursor (per-page, GM keeps each)
var timer := 0
var _open := false
## Column 10, the numbers as shown (param key -> text): the stored value from the boot on, SCANLINES
## not mirrored (Create.gml:154-156, 294-298). Only LEFT and RIGHT write it, not the two RESTOREs
## (update_Brightness.gml:69 and :76-84, update_Main.gml): those leave the old number standing.
var _shown := {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


func is_open() -> bool:
	return _open


## state_OPEN_INIT (Step.gml:13-22): reset_cursors(Main_ENABLE) + timer.
func open() -> void:
	_open = true
	focus = Focus.MAIN
	main_cursor = MAIN_ENABLE
	_reset_sub_cursors()
	timer = DUR1
	show()
	queue_redraw()


func _reset_sub_cursors() -> void:
	for f in EFFECTS:
		sub_cursor[f] = 0


func _close() -> void:
	_open = false
	hide()


func _sfx(theme: String) -> void:
	GameAudio.play_file(str(GameAudio.theme_entry(theme, true).get("file", "")), 0.65)


func _commit() -> void:
	OptionsMenu.save_prefs()     # save_game_pref() on EVERY edit (GM eager)
	GeeEffects.apply(mn)


## The Step pump. Returns true the frame the menu closes (-> GuiState.NONE).
func tick() -> bool:
	if not _open:
		return true
	queue_redraw()
	# input sampling (Step.gml:24-36; all edge-triggered)
	var pr := GameInput.pressed
	var right := (pr & GameInput.R) != 0
	var left := (pr & GameInput.L) != 0
	var down := (pr & GameInput.D) != 0
	var up := (pr & GameInput.U) != 0
	var confirm1: bool = GameInput.pause_pressed or GameInput.jump_pressed
	var confirm2: bool = confirm1 or right
	var backout: bool = GameInput.other1_pressed or GameInput.key_pressed(KEY_ESCAPE) \
		or GameInput.key_pressed(KEY_BACKSPACE)
	if timer > 0:                            # Step.gml:1-4; the pages do nothing until 0
		timer -= 1
		if timer > 0:
			return false
	var on_back: bool = (focus == Focus.MAIN and main_cursor == MAIN_CLOSE) \
		or (focus != Focus.MAIN and str(_sub_ids(focus)[sub_cursor[focus]]) == "back")
	if backout or (on_back and confirm1):
		# update_backout.gml: sub -> MAIN (main cursor kept, sub cursors
		# reset); MAIN -> gui_state_NONE (straight to gameplay)
		_reset_sub_cursors()
		_sfx("_Stab")
		timer = DUR1
		if focus == Focus.MAIN:
			_close()
			return true
		focus = Focus.MAIN
		return false
	if focus == Focus.MAIN:
		_tick_main(up, down, left, right, confirm1)
	else:
		_tick_sub(up, down, left, right, confirm1, confirm2)
	return false


# ---- MAIN (update_Main.gml) --------------------------------------------------
func _tick_main(up: bool, down: bool, left: bool, right: bool, confirm1: bool) -> void:
	if up or down:
		var dir := -1 if up else 1
		var n := MAIN_IDS.size()
		for i in n:
			main_cursor = posmod(main_cursor + dir, n)
			# landable = ENABLE | DEFAULT | (master on && avail) (:14)
			if main_cursor == MAIN_ENABLE or main_cursor == MAIN_DEFAULT \
					or GeeEffects.enabled:
				_sfx("_CursorSpellMenu")
				break
		timer = DUR0
		return
	match main_cursor:
		MAIN_ENABLE:
			if confirm1:
				GeeEffects.enabled = not GeeEffects.enabled
				_commit()                    # update_shaders_surf_resize +
				_sfx("_ChooseChar")          # application_surface_draw_enable
				timer = DUR0
		MAIN_DETAIL:
			if left or right:
				var d := 1 if right else -1
				var v := GeeEffects.scale
				if (d < 0 and v > 2) or (d > 0 and v < 4):   # clamp [2,4]
					GeeEffects.scale = clampi(v + d, 2, 4)
					_commit()
					_sfx("_CursorFileSelect")
					timer = DUR0
		MAIN_DEFAULT:
			if confirm1:
				# RESTORE ALL DEFAULTS: every tunable from the BOOT snapshot;
				# STATE toggles / master / DETAIL untouched (update_Main:105-122)
				for f in EFFECTS:
					for v in EFFECTS[f]["vals"]:
						GeeEffects.p[v[1]] = GeeEffects.boot_snapshot[v[1]]
				_commit()
				_sfx("_ChooseChar")
				timer = DUR0
		2, 3, 4, 5, 6:
			if confirm1:                     # enter the effect sub-page
				for f in EFFECTS:
					if int(EFFECTS[f]["main_row"]) == main_cursor:
						focus = f
				_sfx("_ChooseChar")
				timer = DUR0


# ---- sub-pages (update_Brightness/.../update_Bloom) --------------------------
func _sub_ids(f: int) -> Array:
	var ids := ["state"]
	for v in EFFECTS[f]["vals"]:
		ids.append(str(v[1]))                # the param key doubles as the id
	ids.append("default")
	ids.append("back")
	return ids


func _tick_sub(up: bool, down: bool, left: bool, right: bool,
		confirm1: bool, confirm2: bool) -> void:
	var e: Dictionary = EFFECTS[focus]
	var ids := _sub_ids(focus)
	var state_on := int(GeeEffects.p[e["state"]]) > 0
	var cur: int = sub_cursor[focus]
	if up or down:
		var dir := -1 if up else 1
		for i in ids.size():
			cur = posmod(cur + dir, ids.size())
			# landable = STATE | DEFAULT | (effect on && anything) (e.g.
			# update_Bloom.gml:9-26) — BACK unreachable while the effect is off
			if ids[cur] == "state" or ids[cur] == "default" or state_on:
				_sfx("_CursorSpellMenu")
				break
		sub_cursor[focus] = cur
		timer = DUR0
		return
	var id := str(ids[cur])
	if id == "state":
		if confirm2:                         # toggle on confirm OR right
			GeeEffects.p[e["state"]] = 0 if state_on else 1
			_commit()
			_sfx("_ItemDrop")                # SOUND_CONFIRM2
			timer = DUR0
		return
	if id == "default":
		if confirm1:                         # tunables from the boot snapshot
			for v in e["vals"]:
				GeeEffects.p[v[1]] = GeeEffects.boot_snapshot[v[1]]
			_commit()
			_sfx("_ChooseChar")
			timer = DUR0
		return
	if id == "back":
		return                               # handled by the backout guard
	if left or right:
		for v in e["vals"]:
			if str(v[1]) != id:
				continue
			var dir := 1 if right else -1
			if bool(e.get("invert", false)):
				dir = -dir                   # Scanlines (update_Scanlines:52)
			var step: float = v[4][2] if GameInput.other_held(5) \
				else (v[4][1] if GameInput.other_held(6) else v[4][0])
			var val := float(GeeEffects.p[id])
			# the GM adjust guard (`(_val > min && !_DIR) || (_val < max && _DIR)`
			# under GML truthiness: decrement above min, increment below max)
			if (dir < 0 and val > float(v[2])) or (dir > 0 and val < float(v[3])):
				GeeEffects.p[id] = clampf(val + dir * step, float(v[2]), float(v[3]))
				var now := float(GeeEffects.p[id])
				_shown[id] = fmt_val(scan_display(now, float(v[2]), float(v[3]))
					if bool(e.get("invert", false)) else now)
				_commit()
				_sfx("_CursorFileSelect")
				timer = DUR0
		return


# ---- draw (GraphicsEffectsEditor_Draw_GUI) -----------------------------------
## Value display: string_format(v,1,4); a CHANGED Scanlines value shows mirrored
## ((min+max) - v, update_Scanlines.gml:69-72); toggles ON/OFF; DETAIL "nX".
static func fmt_val(v: float) -> String:
	return "%.4f" % v


static func scan_display(v: float, vmin := 0.0, vmax := 1.0) -> float:
	return (vmin + vmax) - v


func shown_val(id: String) -> String:
	return _shown.get(id, fmt_val(float(GeeEffects.boot_snapshot[id])))


func _row_color(active: bool) -> Color:
	return C_BRIGHT if active else C_DIM


func _draw() -> void:
	if not _open:
		return
	var y := YT0
	var on := GeeEffects.enabled
	for i in MAIN_IDS.size():
		var f := _focus_of_row(i)
		var here := focus != Focus.MAIN and f == focus
		UIFont.draw_small(self, XL0, y, MAIN_LABELS[i],
			_row_color(on or i == MAIN_ENABLE or i == MAIN_DEFAULT))
		var value := ""
		var lit := on
		if i == MAIN_ENABLE:
			value = "ON" if on else "OFF"
		elif i == MAIN_DETAIL:
			value = "%dX" % GeeEffects.scale
		elif f != Focus.MAIN and not here:
			var s_on := int(GeeEffects.p[EFFECTS[f]["state"]]) > 0
			value = "ON" if s_on else "OFF"
			lit = on and s_on
		if value != "":
			UIFont.draw_small(self, VALUES_XR - value.length() * 6.0, y, value, _row_color(lit))
		if i == main_cursor:
			_draw_arrow("dwn" if here else "rgt", XL0, y, Palette.GUI2 if here else Palette.GUI1)
		y += PITCH
		if here:                     # the open effect's rows, below its own
			y = _draw_sub(y)


func _draw_arrow(dir: String, x: float, y: float, pal: Array) -> void:
	draw_texture(Palette.recolored("res://assets/ui/spr_arrow_6_%s_0.png" % dir, pal),
		Vector2(x - 12, y - 1))


func _focus_of_row(i: int) -> int:
	for f in EFFECTS:
		if int(EFFECTS[f]["main_row"]) == i:
			return f
	return Focus.MAIN


func _draw_sub(y: float) -> float:
	var e: Dictionary = EFFECTS[focus]
	var ids := _sub_ids(focus)
	var state_on := int(GeeEffects.p[e["state"]]) > 0
	var cur: int = sub_cursor[focus]
	for j in ids.size():
		var id := str(ids[j])
		var lbl := ""
		var value := ""
		var col := _row_color(GeeEffects.enabled and state_on)
		match id:
			"state":
				lbl = "STATE"
				value = "ON" if state_on else "OFF"
			"default":
				lbl = "RESTORE DEFAULTS"
			"back":
				lbl = "BACK"
			_:
				for v in e["vals"]:
					if str(v[1]) == id:
						lbl = str(v[0])
						value = shown_val(id)
		UIFont.draw_small(self, XL1, y, lbl, col)
		if value != "":
			UIFont.draw_small(self, VALUES_XR - value.length() * 6.0, y, value, col)
		if j == cur:
			_draw_arrow("rgt", XL1, y, Palette.GUI1)
		y += PITCH
	return y
