class_name DebugMenu
extends Control
## In-game DEBUG overlay (NOT part of the GM game — a dev tool, off by default;
## Main._sync_debug_keys hides it unless DevFlags.keys_on()).
## BACKSLASH toggles the clickable button panel; the `=` key toggles a mouse
## crosshair with on-screen x,y coords (recorded to the HOME-key screenshot .json).
##
## Three tabs:
##   ACT — the 14 debug action buttons -> Main.debug_action(id).
##   TLS — dev tools: give/take item + spell bits (live checkboxes over
##         Player.items / Player.spells_learned), a room-brightness override
##         slider (Main.dbg_light_override, AUTH = back to authored), and a
##         SaveGame quest-flag viewer (click a row to clear it; the text field
##         sets an arbitrary key in the `quests` set).
##   INS — VIEW (toggle hitbox overlay) + CLR (drop the last selection). When the
##         debug mouse is on, LEFT-CLICK in the world selects an object hitbox by
##         priority (link > enemies > npc > objects > terrain); the tab shows live,
##         per-frame info for every selected object. (VIEW is independent of the
##         mouse toggle; only VIEW toggles hitbox viewing.) The alignment tool
##         row (UP/DOWN/LEFT/RIGHT, Shift = 8px tile step) nudges the LAST
##         selected object's real position (xl/yt + position); a live readout
##         shows scene/obj/ver/spawn_i + authored-vs-current delta, and LOG
##         appends that line to user://alignment_log.txt (+stdout).
## The whole panel is scaled to 50% so all 14 buttons fit on screen.

var main: Node = null
var mouse_visible := false

const PANEL_SCALE := 0.5

# [action id, button label]
const ACT_BUTTONS := [
	["INV", "INV"], ["REFILL", "REFILL"], ["ATKUP", "ATKUp"], ["MAGUP", "MAGUP"],
	["LIFUP", "LIFUP"], ["STABUP", "STABUP"], ["STABDOWN", "STABDOWN"],
	["QITM", "QItm"], ["NQITM", "NQItm"], ["ITEMS", "ITEMS"],
	["HEART", "Heart"], ["MAG", "MAG"], ["PBAG", "PBAG"], ["KEY", "KEY"],
]

var _panel: PanelContainer
var _tab_act: VBoxContainer
var _tab_ins: VBoxContainer
var _info_bg: PanelContainer
var _info_box: VBoxContainer
var _align_label: Label         # INS tab: identity+delta readout for the LAST selection

# --- TLS (tools) tab state ---
const SPELL_BITS := [[1, "SHIELD"], [2, "JUMP"], [4, "LIFE"], [8, "FAIRY"],
	[16, "FIRE"], [32, "REFLECT"], [64, "ENIGMA"], [128, "THUNDER"], [256, "SUMMON"]]
var _tab_tools: VBoxContainer
var _item_checks: Array = []    # each: [CheckBox, item bit]
var _spell_checks: Array = []   # each: [CheckBox, spell bit]
var _light_slider: HSlider
var _light_label: Label
var _quest_list: VBoxContainer
var _quest_edit: LineEdit
var _speed_label: Label         # always-on top-right engine SPEED readout
var _selection: Array = []      # each: {kind, node?/cell?} pick dict from Main.debug_pick_at


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # overlay is click-through; buttons/panel catch their own
	z_index = 200
	_build()
	set_process(true)


func _build() -> void:
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.5, 0.5, 0.5, 0.1)      # transparent grey (~10%, see-through)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.position = Vector2.ZERO                # top-left corner of the screen
	_panel.scale = Vector2(PANEL_SCALE, PANEL_SCALE)   # "scale it down by 50%"
	_panel.visible = false                        # hidden until BACKSLASH
	add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 1)
	_panel.add_child(root)

	# tab selector row
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 1)
	root.add_child(tabs)
	var b_act := Button.new()
	b_act.text = "ACT"
	b_act.focus_mode = Control.FOCUS_NONE
	b_act.pressed.connect(_show_tab.bind(0))
	tabs.add_child(b_act)
	var b_ins := Button.new()
	b_ins.text = "INS"
	b_ins.focus_mode = Control.FOCUS_NONE
	b_ins.pressed.connect(_show_tab.bind(1))
	tabs.add_child(b_ins)
	var b_tls := Button.new()
	b_tls.text = "TLS"
	b_tls.focus_mode = Control.FOCUS_NONE
	b_tls.pressed.connect(_show_tab.bind(2))
	tabs.add_child(b_tls)

	# tab 1 — actions
	_tab_act = VBoxContainer.new()
	_tab_act.add_theme_constant_override("separation", 1)
	root.add_child(_tab_act)
	for entry in ACT_BUTTONS:
		var b := Button.new()
		b.text = entry[1]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(96, 0)
		b.pressed.connect(_on_action.bind(entry[0]))
		_tab_act.add_child(b)

	# tab 2 — inspector
	_tab_ins = VBoxContainer.new()
	_tab_ins.add_theme_constant_override("separation", 1)
	_tab_ins.visible = false
	root.add_child(_tab_ins)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	_tab_ins.add_child(row)
	var b_view := Button.new()
	b_view.text = "VIEW"
	b_view.focus_mode = Control.FOCUS_NONE
	b_view.pressed.connect(_on_action.bind("VIEW"))
	row.add_child(b_view)
	var b_clr := Button.new()
	b_clr.text = "CLR"
	b_clr.focus_mode = Control.FOCUS_NONE
	b_clr.pressed.connect(_on_clr)
	row.add_child(b_clr)
	var b_mouse := Button.new()
	b_mouse.text = "MOUSE"
	b_mouse.focus_mode = Control.FOCUS_NONE
	b_mouse.pressed.connect(toggle_mouse)   # same as the `=` key
	row.add_child(b_mouse)
	# alignment tool: nudge the LAST selected object by 1px per press (hold
	# Shift for an 8px tile step); LOG appends the identity+delta readout line
	# to user://alignment_log.txt (and stdout) for the defect report.
	var nudge_row := HBoxContainer.new()
	nudge_row.add_theme_constant_override("separation", 2)
	_tab_ins.add_child(nudge_row)
	for spec in [["UP", 0, -1], ["DOWN", 0, 1], ["LEFT", -1, 0], ["RIGHT", 1, 0]]:
		var nb := Button.new()
		nb.text = str(spec[0])
		nb.focus_mode = Control.FOCUS_NONE
		nb.pressed.connect(_on_nudge.bind(int(spec[1]), int(spec[2])))
		nudge_row.add_child(nb)
	var b_log := Button.new()
	b_log.text = "LOG"
	b_log.focus_mode = Control.FOCUS_NONE
	b_log.pressed.connect(_on_log)
	nudge_row.add_child(b_log)
	# viewer data: a 30%-solid dark-grey background behind a per-selection grid
	_info_bg = PanelContainer.new()
	var isb := StyleBoxFlat.new()
	isb.bg_color = Color(0.1, 0.1, 0.1, 0.3)             # 30% solid dark grey (readable)
	isb.content_margin_left = 3
	isb.content_margin_right = 3
	isb.content_margin_top = 2
	isb.content_margin_bottom = 2
	_info_bg.add_theme_stylebox_override("panel", isb)
	_info_bg.custom_minimum_size = Vector2(320, 44)
	_tab_ins.add_child(_info_bg)
	_info_box = VBoxContainer.new()
	_info_box.add_theme_constant_override("separation", 1)
	_info_bg.add_child(_info_box)
	# live identity + authored-vs-current delta for the LAST selection (green,
	# under the viewer): one screenshot after nudging carries the full report.
	_align_label = Label.new()
	_align_label.add_theme_font_size_override("font_size", 16)
	_align_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.55))
	_align_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_align_label.custom_minimum_size = Vector2(640, 0)
	_tab_ins.add_child(_align_label)

	# tab 3 — tools (give items/spells, brightness override, quest flags)
	_tab_tools = VBoxContainer.new()
	_tab_tools.add_theme_constant_override("separation", 2)
	_tab_tools.visible = false
	root.add_child(_tab_tools)
	_build_tools()

	# always-on top-right engine-speed readout (bright green, DEL/PgUp/PgDn state).
	# A direct child of the overlay so it shows even when the button panel is hidden.
	_speed_label = Label.new()
	_speed_label.add_theme_font_size_override("font_size", 18)
	_speed_label.add_theme_color_override("font_color", Color(0.15, 1.0, 0.2))  # bright green
	_speed_label.add_theme_color_override("font_outline_color", Color.BLACK)    # readable over any scene
	_speed_label.add_theme_constant_override("outline_size", 5)
	_speed_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speed_label.text = "SPEED: 100%"
	add_child(_speed_label)
	# NOTE: this overlay Control is 0-size (its parent is a CanvasLayer), so anchors
	# don't work -- the label is positioned absolutely from the viewport in _process.


func _show_tab(which: int) -> void:
	_tab_act.visible = which == 0
	_tab_ins.visible = which == 1
	_tab_tools.visible = which == 2
	if which == 2:
		_sync_tools()          # reflect the CURRENT bits/flags when the tab opens


func _on_action(action_id: String) -> void:
	if main != null and main.has_method("debug_action"):
		main.debug_action(action_id)


# --- TLS (tools) tab -----------------------------------------------------------


## Build the tools tab: item/spell give-take checkboxes, the room-brightness
## override slider, and the quest-flag viewer. Static structure only — live
## state is pulled by _sync_tools() each time the tab opens.
func _build_tools() -> void:
	# a) item bits (items.json registry names) + spell bits (all 9)
	_tab_tools.add_child(_mk_label("ITEMS (Player.items bits)", Color(1, 0.9, 0.4)))
	var igrid := GridContainer.new()
	igrid.columns = 5
	igrid.add_theme_constant_override("h_separation", 6)
	_tab_tools.add_child(igrid)
	ItemPickup.known("")                       # force-load the registry
	var by_bit := {}                           # bit -> label (dedupe shared bits)
	for name in ItemPickup._registry:
		var b := int(ItemPickup._registry[name].get("bit", 0))
		if b > 0 and not by_bit.has(b):
			by_bit[b] = str(ItemPickup._registry[name].get("type", name)).trim_prefix("_")
	var bits: Array = by_bit.keys()
	bits.sort()
	for b in bits:
		var cb := _mk_check(str(by_bit[b]))
		cb.toggled.connect(func(on: bool):
			if on:
				Player.items |= int(b)
			else:
				Player.items &= ~int(b))
		igrid.add_child(cb)
		_item_checks.append([cb, int(b)])
	_tab_tools.add_child(_mk_label("SPELLS (Player.spells_learned bits)", Color(1, 0.9, 0.4)))
	var sgrid := GridContainer.new()
	sgrid.columns = 5
	sgrid.add_theme_constant_override("h_separation", 6)
	_tab_tools.add_child(sgrid)
	for e in SPELL_BITS:
		var sb := int(e[0])
		var cb := _mk_check(str(e[1]))
		cb.toggled.connect(func(on: bool):
			if on:
				Player.spells_learned |= sb
			else:
				Player.spells_learned &= ~sb)
		sgrid.add_child(cb)
		_spell_checks.append([cb, sb])
	# b) room-brightness override (dark rooms): drives Main.dbg_light_override
	# through the same _tick_room_light recompute the torch/candle logic uses.
	# AUTH = back to the authored value. (No effect in non-dark-class rooms.)
	_tab_tools.add_child(_mk_label("ROOM BRIGHTNESS (dark rooms, 0..2)", Color(1, 0.9, 0.4)))
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 6)
	_tab_tools.add_child(lrow)
	_light_slider = HSlider.new()
	_light_slider.min_value = 0
	_light_slider.max_value = 2
	_light_slider.step = 1
	_light_slider.custom_minimum_size = Vector2(160, 24)
	_light_slider.focus_mode = Control.FOCUS_NONE
	_light_slider.value_changed.connect(func(v: float):
		if main != null:
			main.dbg_light_override = int(v))
	lrow.add_child(_light_slider)
	var b_auth := Button.new()
	b_auth.text = "AUTH"
	b_auth.focus_mode = Control.FOCUS_NONE
	b_auth.pressed.connect(func():
		if main != null:
			main.dbg_light_override = -1)
	lrow.add_child(b_auth)
	_light_label = _mk_label("", Color.WHITE)
	lrow.add_child(_light_label)
	# c) quest flags: SaveGame.quests (true-latch set) + the valued maps
	# (eyenocc/challenges/kakusu). Click a row to CLEAR it; the text field
	# sets an arbitrary key in the `quests` set (Enter to commit).
	_tab_tools.add_child(_mk_label("QUEST FLAGS (click a row to clear)", Color(1, 0.9, 0.4)))
	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 6)
	_tab_tools.add_child(qrow)
	_quest_edit = LineEdit.new()
	_quest_edit.placeholder_text = "set quests key (Enter)"
	_quest_edit.custom_minimum_size = Vector2(280, 0)
	_quest_edit.text_submitted.connect(func(t: String):
		var k := t.strip_edges()
		if k != "":
			SaveGame.set_quest(k)
		_quest_edit.text = ""
		_rebuild_quests())
	qrow.add_child(_quest_edit)
	var b_rf := Button.new()
	b_rf.text = "RFRSH"
	b_rf.focus_mode = Control.FOCUS_NONE
	b_rf.pressed.connect(_rebuild_quests)
	qrow.add_child(b_rf)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(460, 260)
	_tab_tools.add_child(scroll)
	_quest_list = VBoxContainer.new()
	_quest_list.add_theme_constant_override("separation", 0)
	scroll.add_child(_quest_list)


func _mk_check(txt: String) -> CheckBox:
	var cb := CheckBox.new()
	cb.text = txt
	cb.focus_mode = Control.FOCUS_NONE
	cb.add_theme_font_size_override("font_size", 16)
	return cb


## Pull the CURRENT bits/flags into the tab (called when the tab opens).
func _sync_tools() -> void:
	for e in _item_checks:
		(e[0] as CheckBox).set_pressed_no_signal((Player.items & int(e[1])) != 0)
	for e in _spell_checks:
		(e[0] as CheckBox).set_pressed_no_signal((Player.spells_learned & int(e[1])) != 0)
	if main != null and _light_slider != null:
		var ovr := int(main.dbg_light_override)
		_light_slider.set_value_no_signal(float(ovr) if ovr >= 0 else float(int(main.rm_brightness)))
	_rebuild_quests()


## Rebuild the quest-flag rows: the `quests` set + the valued maps. Clicking a
## row erases that key (for the true-latch set that IS the toggle-off; re-add
## via the text field).
func _rebuild_quests() -> void:
	if _quest_list == null:
		return
	for c in _quest_list.get_children():
		c.free()
	var maps := [["quests", SaveGame.quests], ["eyenocc", SaveGame.eyenocc],
		["challenges", SaveGame.challenges], ["kakusu", SaveGame.kakusu]]
	for m in maps:
		var map_name: String = m[0]
		var d: Dictionary = m[1]
		var keys: Array = d.keys()
		keys.sort()
		for k in keys:
			var b := Button.new()
			b.text = "%s: %s = %s" % [map_name, str(k), str(d[k])]
			b.focus_mode = Control.FOCUS_NONE
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.add_theme_font_size_override("font_size", 16)
			b.pressed.connect(func():
				d.erase(k)
				_rebuild_quests())
			_quest_list.add_child(b)
	if _quest_list.get_child_count() == 0:
		_quest_list.add_child(_mk_label("(no flags set)"))


## Nudge the LAST selected object: +-1px per press, Shift = +-8 (tile step).
func _on_nudge(dx: int, dy: int) -> void:
	if _selection.is_empty():
		return
	var step := 8 if Input.is_key_pressed(KEY_SHIFT) else 1
	if main != null and main.has_method("debug_nudge"):
		main.debug_nudge(_selection.back(), dx * step, dy * step)


## LOG: append the LAST selection's readout line to user://alignment_log.txt.
func _on_log() -> void:
	if _selection.is_empty():
		return
	if main != null and main.has_method("debug_align_log"):
		main.debug_align_log(_selection.back())
	GameAudio.play("_Sword_Beam")


func _on_clr() -> void:
	if not _selection.is_empty():
		_selection.pop_back()          # drop the LAST hitbox clicked
	GameAudio.play("_StrikeEnemy")     # a removal -> enemy-hit sound


func toggle_menu() -> void:
	_panel.visible = not _panel.visible


## The debug keys were switched off.
func close() -> void:
	_panel.visible = false
	mouse_visible = false
	queue_redraw()


func toggle_mouse() -> void:
	mouse_visible = not mouse_visible
	queue_redraw()


## LEFT-CLICK in the world (mouse on, not over the panel) selects an object hitbox.
func _unhandled_input(e: InputEvent) -> void:
	if not mouse_visible:
		return
	var mb := e as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		if main != null and main.has_method("debug_pick_at"):
			var pick = main.debug_pick_at()
			if pick != null:
				_selection.append(pick)
				while _selection.size() > 3:   # max 3 selections (drop the oldest)
					_selection.pop_front()


func _process(_dt: float) -> void:
	_update_speed_label()              # always-on, cheap (only restrings on change)
	if mouse_visible:
		queue_redraw()                 # crosshair follows the cursor
	if _tab_ins.visible and _panel.visible:
		_refresh_info()                # realtime, every frame
	if _tab_tools.visible and _panel.visible and main != null and _light_label != null:
		var ovr := int(main.dbg_light_override)
		var lt := "rm_brightness=%d  override=%s" % [int(main.rm_brightness),
			(str(ovr) if ovr >= 0 else "auth")]
		if _light_label.text != lt:
			_light_label.text = lt


func _update_speed_label() -> void:
	var txt := "SPEED: %d%%" % int(round(GameObj.engine_speed * 100.0))
	if GameObj.engine_paused:
		txt += "  (PAUSED)"
	if _speed_label.text != txt:
		_speed_label.text = txt
	# right-align to the viewport (the overlay Control itself has 0 size)
	var vw := get_viewport_rect().size.x
	_speed_label.position = Vector2(vw - _speed_label.get_minimum_size().x - 6.0, 4.0)


func _mk_label(txt: String, col := Color.WHITE, minw := 0.0) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 16)   # scaled 0.5 -> ~8px on screen
	l.add_theme_color_override("font_color", col)
	l.text = txt
	if minw > 0.0:
		l.custom_minimum_size = Vector2(minw, 0)
	return l


## Rebuild the viewer each frame: per selection a header + a 3-column key:value grid.
func _refresh_info() -> void:
	if main == null or not main.has_method("debug_object_info"):
		return
	for c in _info_box.get_children():
		c.free()
	# alignment readout follows the LAST selection (empty for terrain picks)
	if _selection.is_empty() or not main.has_method("debug_align_info"):
		_align_label.text = ""
	else:
		_align_label.text = str(main.debug_align_info(_selection.back()))
	if _selection.is_empty():
		_info_box.add_child(_mk_label("(mouse on, click a hitbox to inspect)"))
		return
	for i in _selection.size():
		var fields: Array = main.debug_object_info(_selection[i])
		if fields.is_empty():
			continue
		_info_box.add_child(_mk_label("[%d] %s" % [i + 1, str(fields[0])], Color(1, 0.9, 0.4)))
		var grid := GridContainer.new()
		grid.columns = 3                                  # key:value | key:value | key:value
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 0)
		_info_box.add_child(grid)
		for j in range(1, fields.size()):
			grid.add_child(_mk_label(str(fields[j]), Color.WHITE, 96.0))


func _draw() -> void:
	if not mouse_visible:
		return
	var m := get_local_mouse_position()
	var col := Color(1.0, 0.95, 0.1)              # yellow crosshair
	draw_line(m - Vector2(9, 0), m + Vector2(9, 0), col, 1.0)
	draw_line(m - Vector2(0, 9), m + Vector2(0, 9), col, 1.0)
	draw_circle(m, 2.0, Color(0.9, 0.1, 0.1))
	var font := ThemeDB.fallback_font
	var txt := "%d, %d" % [int(m.x), int(m.y)]
	var at := m + Vector2(12, 5)
	draw_string(font, at + Vector2(1, 1), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.BLACK)
	draw_string(font, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
