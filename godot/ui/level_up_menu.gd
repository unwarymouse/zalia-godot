class_name LevelUpMenu
extends Control
## The auto-popping LEVEL-UP subscreen (GM update_LevelUp.gml 10-case ladder;
## chrome per LevelUpMenu_Create.gml / LevelUpMenu_Draw.gml / usd_LevelUpMenu.gml).
## Unlike the pause menu this is NOT opened by a button: update_xp
## (gml_Script_update_xp.gml) drains xpPending into xp every frame and, when
## `xp >= xpNext` and no other GUI is up, the menu auto-opens (update_menus.gml
## :12-16, and update_xp.gml:37-40). The player then raises ONE of ATTACK /
## MAGIC / LIFE (or CANCEL): the pick subtracts that stat's xp threshold, bumps
## the stat (capped at 9 -> +1 life), recomputes xpNext, then a ~154-frame
## ceremony refills MP (magic) or HP (life) before the window slides shut.
##
## Ladder — one step per frame, mirroring GM `g.menu_state`:
##   0 arm -> 1 open (+_OpenGUI) -> 2 preselect the affordable stat + CAN_LVL
##   flags -> 3 idle -> 4 slide-open (built_count +1/frame up to ROWS>>1 = 10,
##   seeding the per-stat NEXT counters) -> 5 interactive (Down/Up steps the
##   cursor via gui_tmr_cursor_v, skipping unaffordable stats, +_CursorSpellMenu;
##   Pause confirms -> update_LevelUp_1a + _LevelUp) -> 6 arm ceremony ->
##   7 ceremony (154f; the leveled stat's NEXT counter animates old->new, icon
##   blinks) -> 8 -> 9 slide-close (built-- to < 0) -> 10 done. update_stat_restore
##   drains MP/HP into the meter while menu_state > 5 (update_LevelUp.gml:148-151).

const CLMS := 14               # GUI_WIN_CLMS1 (LevelUpMenu_Create:29)
const ROWS := 20               # 2 + 3 + LVL_SECTION_ROWS(5) * 3 (Create:27-29)
const CELL := 8
const ANIM_FRAMES_DEF := 10    # ROWS >> 1 (Create:74) = slide length
const OPTION_CANCEL := 3       # Create:77 (cursor cycles 0..3 & 3)
const LEVEL_UP_TIME := 154     # update_LevelUp.gml:91 ceremony length

# --- GM cell layout (LevelUpMenu_Create) -----------------------------------
const SECTION_ROW0 := 4        # LVL_SECTIONS_ROW
const SECTION_ROWS := 5        # LVL_SECTION_ROWS
const CLM_NAME := 7            # CLM_LVL_TEXT = CLMS-1-len("ATTACK")
const CLM_ICON := 4            # CLM_LVL_ICON = CLMS-1-9
const CLM_XP := 1             # CLM_XP

const STAT_NAMES := ["ATTACK", "MAGIC", "LIFE"]
## global.SPR_ICON_ATK / _MAG / _LIF = 669 / 670 / 671 (g_Create.gml:1123-1128)
const ICON_KEYS := ["spr_Menu_Sword_icon_1a", "spr_menu_bottle_icon", "spr_Menu_Heart_icon_1a"]
## ts_Menu01 frame tiles (dl_MenuFrame_TSRC, same trio the options window
## uses): "0" horizontal bar 0x20, "1" vertical bar 0x21, "2" corner 0x22.
const FRAME_TSRC := [0x20, 0x21, 0x22]
## The T-junction column of the NEXT/UP header box: strReplaceAt(_POS) with
## _POS = len("NEXT")+2 = 6, GM 1-based -> 0-based col 5 (Create:82-88).
const NEXT_T_COL := 5

var menu_state := 0            # 0 = closed; 1..10 = the GM ladder
var built_count := 0           # g.menu_built_count (slide progress)
var _active := false
var level_up_idx := OPTION_CANCEL   # g.level_up_idx (0 ATK / 1 MAG / 2 LIF / 3 CANCEL)
var level_up_timer := 0        # g.level_up_timer (ceremony countdown)
var _xp_next_stat := [0, 0, 0] # dl_xp_next_stat (shown NEXT cost per stat)
var _can_lvl := [false, false, false]   # IDX_CAN_LVL
var _player: Player = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()


## Auto-opened by MenuDirector when Player.xp >= Player.xp_next (GM has no open
## press — the drain in main.update_xp pops it). Seeds the shown NEXT counters.
func open(player: Player) -> void:
	_player = player
	menu_state = 0
	built_count = 0
	level_up_timer = 0
	level_up_idx = OPTION_CANCEL
	for i in 3:
		_xp_next_stat[i] = Player.xp_next_for(i)
		_can_lvl[i] = Player.xp_next_for(i) <= Player.xp
	_active = true
	show()


func is_open() -> bool:
	return _active


## Closed at once, without the steps of tick().
func drop() -> void:
	_active = false
	menu_state = 0
	built_count = 0
	_player = null
	hide()


## One ladder step per frame (GM update_LevelUp.gml). Returns true the frame the
## menu finishes closing, so MenuDirector can drop back to GuiState.NONE.
func tick() -> bool:
	if menu_state > 0:                             # update_menus.gml:43-46
		MenuDirector.hide_objects(self, _player)
	match menu_state:
		0:
			menu_state = 1
		1:
			_sfx("_OpenGUI")
			menu_state = 2
		2:
			# preselect the stat whose threshold == xpNext (the cheapest/affordable
			# one, since xp >= xpNext on open); else land on CANCEL. (:11-24)
			level_up_idx = OPTION_CANCEL
			if Player.xp_next_for(0) == Player.xp_next:
				level_up_idx = 0
			elif Player.xp_next_for(1) == Player.xp_next:
				level_up_idx = 1
			elif Player.xp_next_for(2) == Player.xp_next:
				level_up_idx = 2
			for i in 3:
				_can_lvl[i] = Player.xp_next_for(i) <= Player.xp
			menu_state = 3
		3:
			menu_state = 4
		4:
			built_count = (built_count + 1) & 255
			# usd_LevelUpMenu.gml:13-19 — seed the shown NEXT cost per stat
			for i in 3:
				_xp_next_stat[i] = Player.xp_next_for(i)
			if built_count >= ANIM_FRAMES_DEF:
				menu_state = 5
		5:
			var v := GameInput.cursor_v()
			if v != 0:
				_navigate(v)
				_sfx("_CursorSpellMenu")
			if GameInput.pause_pressed:
				Player.apply_level(level_up_idx)       # update_LevelUp_1a.gml
				if level_up_idx != OPTION_CANCEL:
					_sfx("_LevelUp")
				menu_state = 6
		6:
			GameInput.gui_timer1 = 96 if level_up_idx == OPTION_CANCEL else 32
			menu_state = 7
		7:
			# ceremony (:88-126): 154f, or 0 for CANCEL. While the leveled stat's
			# shown NEXT climbs old->new the timer is kept alive (=1).
			if level_up_timer == 0:
				level_up_timer = LEVEL_UP_TIME
			if level_up_timer > 0:
				level_up_timer -= 1
			if level_up_idx != OPTION_CANCEL:
				var diff: int = Player.xp_next_for(level_up_idx) - int(_xp_next_stat[level_up_idx])
				if diff < 0:                           # only with an adventure's costs: nothing to count up
					_xp_next_stat[level_up_idx] = Player.xp_next_for(level_up_idx)
				elif diff != 0:
					_xp_next_stat[level_up_idx] = int(_xp_next_stat[level_up_idx]) + (10 if diff >= 10 else 1)
					if level_up_timer == 0:
						level_up_timer = 1
			if level_up_idx == OPTION_CANCEL:
				level_up_timer = 0
			GameInput.gui_timer1 = (GameInput.gui_timer1 - 1) & 255
			if level_up_timer == 0:
				menu_state = 8
		8:
			menu_state = 9
		9:
			built_count -= 1
			if built_count < 0:
				menu_state = 10
		10:
			_active = false
			built_count = 0
			menu_state = 0
			hide()
			queue_redraw()
			return true
	# update_stat_restore runs from state 6 on (menu_state > 5, :148-151)
	if menu_state > 5:
		Player.update_stat_restore()
	queue_redraw()
	return false


# ============================ cursor ======================================
## update_LevelUp.gml:47-65 — advance the cursor (Down = +1, else −1 per
## sign_(Down_held)); skip unaffordable stats; land on CANCEL only when some
## stat costs more than xpNext (else keep advancing). Bounded to 4 steps.
func _navigate(v: int) -> void:
	var dir := 1 if (v & GameInput.D) != 0 else -1
	for _step in 4:
		level_up_idx = (level_up_idx + dir) & 3
		if level_up_idx == OPTION_CANCEL:
			var cancel_ok := false
			for j in 3:
				if Player.xp_next_for(j) > Player.xp_next:
					cancel_ok = true
					break
			if cancel_ok:
				break
		elif Player.xp >= Player.xp_next_for(level_up_idx):
			break


func _sfx(theme: String) -> void:
	if Svc.audio != null:
		Svc.audio.play(theme)


# ============================ draw ========================================
## GM usd_LevelUpMenu / LevelUpMenu_Draw. cnt_draw_rows = menu_built_count << 1
## reveals the window top-to-bottom (the 525 fill + the srf_FRAME tiling are
## drawn PARTIALLY, and every element is gated by its own cell row — so the
## contents appear DURING the slide, exactly the GM surface-part behavior).
func _draw() -> void:
	if not _active:
		return
	var vis := clampi(built_count << 1, 0, ROWS)
	if vis <= 0:
		return
	var w := CLMS * CELL
	var ox := float(GmView.menu_x())               # usd_LevelUpMenu.gml:1-2
	var oy := 62.0
	var h := vis * CELL
	# fill: sprite 525 stretch tinted background_colour = the scene's backdrop
	# (LevelUpMenu_Draw:35) — mirrors pause_menu.gd.
	var fill := Color.BLACK
	if is_inside_tree():
		var mn: Node = get_tree().current_scene
		if mn != null and "backdrop_color" in mn:
			fill = mn.backdrop_color
	draw_rect(Rect2(ox, oy, w, h), fill)
	_frame_tiles(ox, oy, vis)
	_draw_contents(ox, oy, vis)


func _draw_contents(ox: float, oy: float, vis: int) -> void:
	# header box (Create:49-61): "NEXT"/"UP" stacked at col 1 rows 1-2, CANCEL
	# right-aligned at (CLMS-1-6, 2)
	_text(ox, oy, 1, 1, "NEXT", vis)
	_text(ox, oy, 1, 2, "UP", vis)
	_text(ox, oy, CLM_NAME, 2, "CANCEL", vis)
	for i in 3:
		var name_row := (SECTION_ROW0 + SECTION_ROWS * i) + 1     # IDX_TEXT_ROW
		var next_row := name_row + 1                              # xp cost row
		var icon_row := (SECTION_ROW0 + SECTION_ROWS * i + SECTION_ROWS) - 1
		_text(ox, oy, CLM_NAME, name_row, STAT_NAMES[i], vis)
		_text(ox, oy, CLM_XP, next_row, str(int(_xp_next_stat[i])), vis)
		# level icons — hidden while the leveled stat blinks off during ceremony
		if not (menu_state == 7 and level_up_idx == i and (GameInput.gui_timer1 & 8) != 0):
			_icons(ox, oy, icon_row, i, vis)
		# "WILL / GO UP" under the selected, affordable stat (Draw:96-114)
		if level_up_idx == i and _can_lvl[i]:
			_text(ox, oy, CLM_NAME, name_row + 1, "WILL", vis)
			_text(ox, oy, CLM_NAME, name_row + 2, "GO UP", vis)
	_cursor_arrow(ox, oy, vis)


func _text(ox: float, oy: float, col: int, row: int, s: String, vis: int) -> void:
	if vis <= row:
		return
	UIFont.draw(self, ox + col * CELL, oy + row * CELL, s)


func _icons(ox: float, oy: float, row: int, stat: int, vis: int) -> void:
	if vis <= row:
		return
	var tex := PauseMenu._icon(ICON_KEYS[stat])
	var y := oy + row * CELL + 1                    # Draw:76 _y += 1
	for j in _stat_level(stat):
		draw_texture(tex, Vector2(ox + CLM_ICON * CELL + j * CELL, y))


## Cursor arrow just left of the selected option (Draw:48-53: TEXT_CLM-1, TEXT_ROW).
func _cursor_arrow(ox: float, oy: float, vis: int) -> void:
	var arow := 2 if level_up_idx == OPTION_CANCEL else (SECTION_ROW0 + SECTION_ROWS * level_up_idx) + 1
	if vis <= arow:
		return
	draw_texture(PauseMenu._icon("spr_Menu_Selector_arrow_1a"),
		Vector2(ox + (CLM_NAME - 1) * CELL, oy + arow * CELL))


func _stat_level(stat: int) -> int:
	match stat:
		0:
			return Player.atk_level
		1:
			return Player.level_mag
		2:
			return Player.level_lif
	return 0


## GM frame tiling (LevelUpMenu_Create:78-103 dl_tsrc_data -> Draw:1-47
## srf_FRAME): per-row tile strings over the 14x20 grid —
##   row 0                 : corner + hbars + corner, T-corner at col 5
##   rows 1-2              : side vbars + a vbar at col 5 (the NEXT/UP box)
##   row 3                 : corner + hbars + corner, T at col 5
##   rows 4, 9, 14, 19     : corner + hbars + corner (section separators +
##                           the bottom border — Create:100-103, 4 iterations)
##   every other row       : side vbars only
## Tiles = dl_MenuFrame_TSRC out of ts_Menu01 (hbar 0x20 / vbar 0x21 /
## corner 0x22), revealed with the partial surface (rows < vis).
func _frame_tiles(ox: float, oy: float, vis: int) -> void:
	var ts := Palette.recolored(Palette.MENU_TILES, Palette.GUI1)
	for i in mini(vis, ROWS):
		var horiz := i == 0 or i == 3 or i == SECTION_ROW0 \
			or i == SECTION_ROW0 + SECTION_ROWS or i == SECTION_ROW0 + SECTION_ROWS * 2 \
			or i == SECTION_ROW0 + SECTION_ROWS * 3
		var next_box := i == 1 or i == 2
		for j in CLMS:
			var idx := -1
			if horiz:
				idx = 2 if (j == 0 or j == CLMS - 1
					or ((i == 0 or i == 3) and j == NEXT_T_COL)) else 0
			elif j == 0 or j == CLMS - 1 or (next_box and j == NEXT_T_COL):
				idx = 1
			if idx < 0:
				continue
			var t: int = FRAME_TSRC[idx]
			draw_texture_rect_region(ts,
				Rect2(ox + (j << 3), oy + (i << 3), 8, 8),
				Rect2((t & 15) << 3, (t >> 4) << 3, 8, 8))
