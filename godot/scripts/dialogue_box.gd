class_name DialogueBox
extends Control
## Zelda II dialogue window, GM-exact (update_Dialogue.gml + DialogueWindow_
## Create/Draw.gml):
##  - FIXED 14x10 tile window (GUI_WIN_CLMS1=14 g_Create:1116, ROWS_DEF=10) at
##    drawX = ((viewXC-8)>>4)<<4 (+56 in 2-page rooms), drawY = viewYT + 46
##    (Menu_Create Y_BASE) -- the top-right box in the reference shots.
##  - ALL state advances in tick(), once per 60 Hz gameplay step -- GM calls
##    update_Dialogue from update_menus (g_Step_A1.gml:15-21) inside g_Step's
##    gameplay branch, so it freezes with the quit/options menus
##    (g_Step.gml:57), the DEL pause (can_update_frame, g_Step.gml:21) and any
##    frame that does not reach the side-scroll tick. _process is visual-only.
##  - Sub-state machine (update_Dialogue.gml:31-111): OPEN0 -> OPEN1 (_OpenGUI,
##    timer 2) -> CSTR1 (menu_built_count +1/frame to rows>>1) -> DLG_0
##    (add_char_tmr = dg_DIALOGUE_DELAYS[speed,0]) -> DLG_1 -> TALK1 (typewriter)
##    -> ACTN0 -> [ACTN1 under gui_state DIALOGUE2] -> ACTN2 (wait for Attack)
##    -> CLOS0 -> DSTR1 (menu_built_count -1/call to -1) -> CLOS1 (the close).
##    `timer` decrements at the top of every call (update_Dialogue.gml:12-15).
##  - CLOSE SHRINK (:666-766): the press only sets CLOS0; the window shrinks
##    one section per call and the box (and the PC freeze, g.pc_lock :748,
##    gui_state :765) ends on the CLOS1 call — 8 calls after the press for the
##    10-row window: CLOS0 1 + DSTR1 (5 -> -1) 6 + CLOS1 1.
##  - TYPEWRITER (TALK1, :338-458): add_char_tmr counts down one per call; at 0
##    one char types and the delay re-arms from row mod_DLG_SPEED=2: char 3,
##    '<' 6, '>' 27 (DialogueWindow_Create.gml:90-116). A run of '_' blanks is
##    consumed in one call (:387-392); _TypeChar plays per typed call unless the
##    last char was a blank (:442-445).
##  - Attack in TALK1 per _Skip_Type: CLOSE jumps to ACTN1/ACTN2 with _0766 = 0
##    (:343-357) so the next call starts the close; TOEND types the rest when
##    writ_char_pos > 0 (:370, else it just skips the timer), NONE is ignored
##    (:358-365). ACTN2 starts the close on Attack (:666-670).
##  - One dialogue string per open (update_Dialogue.gml:128-129: one
##    dm_dialogue entry for datakey + dialogue_ver); line ends are only
##    CHAR_END_LINE1 '<' / CHAR_END_LINE2 '>' (g_Create.gml:316-317).
##  - Zelda types (dm_dialogue Zelda01/02 _Type, DialogueWindow_Create.gml:69-70)
##    draw no window and play no sounds (update_Dialogue.gml:19-29). ZLDA1 types
##    at row 4 (16; 0 after a space) and never leaves TALK1 (:414-425, :449-452);
##    ZLDA2 types at 12 per char (:434-437).
##  - Hylian tablet translate beat runs AUTOMATICALLY at ACTN0 (:567-574).
##  - YES/NO (gui_state_DIALOGUE3, open_choice; the NPC_B/NPC_D offers):
##    the window builds to ROWS_SHOP = ROWS_DEF + 2 rows (:98-105), CSTR1
##    zeroes cursor_option, and ACTN0 (:543-566) owns the input: a cursor
##    that is not exactly one of L/R becomes L (YES); a held L/R different
##    from it toggles (^3) when tmr_cursor_1 (Menu_Create:7, never reset) is
##    0, re-arming it to 7, _CursorSpellMenu; Pause_pressed plays
##    _CursorFileSelect and closes (timer 2 -> CLOS0). The caller reads
##    DialogueBox.cursor_option (L = YES) once the box is gone.
## Window: the menu tiles over the room's background colour (DialogueWindow_Draw.gml:49-93).
## GM draws in world coords snapped to the 16px grid; the port converts to screen space via
## the camera.

static var is_open := false
static var _line := ""            # what an NPC is saying (SecretJokes)
static var room_pages_x := 1     # g.rm_pages_x (2-page rooms shift the box +56)

const CELL := 8
const CLMS := 14                 # GUI_WIN_CLMS1
const ROWS := 10                 # ROWS_DEF
const LINE_H := 16               # draw pitch (_i << 4)
const TEXT_OFF := 16             # TEXT_X_OFF / TEXT_Y_OFF (DialogueWindow_Create:77-78)
const Y_BASE := 46               # Menu_Create:3
const MAX_LINES := 4             # (ROWS - 2) >> 1
# dg_DIALOGUE_DELAYS at mod_DLG_SPEED = 2 (init_mod_control_props:30;
# DialogueWindow_Create:90-116, _val = 3/5):
#   row 0 (open)  max(10, floor(42*3/5)) = 25
#   row 1 (char)  3
#   row 2 ('<')   max(2, floor(11*3/5)) = 6
#   row 3 ('>')   max(8, floor(45*3/5)) = 27
#   row 4 (ZLDA1) copied from column 0 = 16
const DELAY_OPEN := 25
const DELAY_CHAR := 3
const DELAY_LINE1 := 6
const DELAY_LINE2 := 27
const DELAY_ZLDA1 := 16
const DELAY_ZLDA2 := 12          # literal, update_Dialogue.gml:436
const OPEN1_TIMER := 2           # update_Dialogue.gml:75
const HYLIAN_TIMER := 0x20       # update_Dialogue.gml:573
# --- yes/no choice (gui_state_DIALOGUE3; NPC_B / NPC_D offers) ---
const ROWS_SHOP := ROWS + 2      # DialogueWindow_Create.gml:84 (ROWS_DEF + 2)
const CHOICE_CLOSE_TIMER := 2    # update_Dialogue.gml:552 (Pause confirm)
const CURSOR_REPEAT := 7         # update_Dialogue.gml:564 tmr_cursor_1
const TEXT_ACCEPT := "YES"       # DialogueWindow_Create.gml:75
const TEXT_DECLIN := "NO"        # DialogueWindow_Create.gml:76
const ACCEPT_X := 24             # DialogueWindow_Draw.gml:161
const DECLIN_X := 72             # DialogueWindow_Draw.gml:163
const CURSOR_X_R := 64           # DialogueWindow_Draw.gml:167 (cursor on NO)
const CURSOR_X_L := 16           # DialogueWindow_Draw.gml:171 (cursor on YES)
# dialogue _Type for the Zelda instances (DialogueWindow_Create.gml:42-43, 69-70)
const ZNONE := 0
const ZLDA1 := 1
const ZLDA2 := 2
const WHITE := Color("#FCFCFC")
const SIGN_ARROW := "res://assets/ui/spr_arrow_1b_0.png"     # sprite 690, origin 4,4

enum St { OPEN0, OPEN1, CSTR1, DLG_0, DLG_1, TALK1, ACTN0, ACTN1, ACTN2,
	CLOS0, DSTR1, CLOS1 }
const DIALOGUE_DEF := "UNDEFINED"   # DialogueWindow_Create.gml:117

var _skip := "CLOSE"             # the dialogue's _Skip_Type: "CLOSE"/"TOEND"/"NONE"
var _open := false
var _raw := ""                   # the dialogue, control chars intact
var _pos := 0                    # writ_char_pos
var _timer := 0                  # add_char_tmr
var _gm_timer := 0               # DialogueWindow `timer`
var _state: int = St.OPEN0       # g.menu_state
var _typed_flag := false         # g._0766
var _press := false              # Input.Attack_pressed for this step (on_press)
var _ztype := ZNONE              # TYPE_ZLDA1 / TYPE_ZLDA2 / normal
var _built := 0                  # menu_built_count (-1..ROWS>>1)
var _dialogue2 := false          # g.gui_state == gui_state_DIALOGUE2 (NPC_update_2:26)
var _actn1 := Callable()         # the HEART/MAGIC ACTN1 action (:590-601)
var _lesson_page := Callable()     # open_lesson: the DLG_0 arm
var _service_typed := Callable()   # the saver's jingle, with the end of the text (:453-456)
var _lesson_typed := Callable()    # open_lesson: the ACTN0 arm (:464-546)
var _lesson_learnt := Callable()   # ... and the end of its ACTN1 wait (:602-626)
var _lesson_wait := 0              # g.temp_timer1
var _lines_out: PackedStringArray = []
var _box := Rect2()
var _last_gc := -1               # GameObj.gcounter1 at the last tick()
## g.DIALOGUE_WINDOW.cursor_option: 0 until the choice runs (reset at CSTR1,
## update_Dialogue.gml:83), then Input.L (YES, the default :545-548) or
## Input.R (NO). The offering NPC reads it once the box has closed
## (NPC_B_update.gml:51, NPC_D_update.gml:79), so it outlives the box.
static var cursor_option := 0
var _dialogue3 := false          # g.gui_state == gui_state_DIALOGUE3 (choice open)
var _rows := ROWS                # `rows` (CSTR1 :98-105: ROWS_SHOP under DIALOGUE3)
## tmr_cursor_1 (Menu_Create.gml:7 via the Menu parent; DialogueWindow never
## resets it, only update_Dialogue.gml:557-560 counts it down)
var _tmr_cursor := 0
static var _arrow_tex: Texture2D
var _arrow := -1                 # <dk_spawn>_Arrow of the one who talks, -1 = none
## Sound themes this box requested, in order (probe observability; GameAudio
## is a no-op off-tree).
var snd_log: PackedStringArray = []

# --- Hylian tablet (NPC_C 0C_ dialogues, residue R2) ---
# The tablet's page A carries STR_Font = spr_Font_Hyrulian
# (init_data_dialogue:2748/2758/2768) and renders in the 53-glyph Hyrulian
# sheet (same charset order as the game font, white+blue baked). Translate
# beat (update_Dialogue.gml:567-574, ACTN0): once the Hylian page is fully
# typed, with the BOOK (f.items & 1024) and the text unread, GM sets
# HylianText_read, plays aud_play_AdvanceDialogue (_WalkWater02 +
# _CursorSpellMenu x2), sets timer = $20 and returns to CSTR1; DLG_0 then
# re-picks ver 'B' (the translated clue) in the normal font
# (update_Dialogue_1a NPC_C case). HylianText_read resets at OPEN0
# (update_Dialogue.gml:62). No BOOK -> ACTN2, the box waits for Attack.
var _hy_page := false            # current page renders in the Hyrulian font
var _hy_alt := ""                # the translated clue text (ver 'B')
var _hy_done := false            # HylianText_read (per open)
static var _hy_glyphs := {}


func _ready() -> void:
	add_to_group("dialogue_ui")
	hide()


## Open a dialogue (skip type per GM default = CLOSE, update_Dialogue.gml:345).
## `ztype` = ZLDA1/ZLDA2 for the Zelda dialogue types (update_Dialogue.gml:
## 19-29). GM opens from the GO pump / cutscene_update, AFTER update_menus, so
## the first update_Dialogue call is the NEXT step: the current gcounter1 is
## marked consumed so the fallback does not tick on the opening frame.
func open_text(raw: String, skip: String = "CLOSE", ztype: int = ZNONE) -> void:
	var txt := raw                          # a blank in front counts: the signs of the towns begin with one
	if txt.strip_edges() == "":
		txt = DIALOGUE_DEF                  # val(..., dialogue_DEF) (:129)
	if _open and _raw == txt:
		return                              # same dialogue already up
	_skip = skip
	_open = true
	is_open = true
	_line = txt
	SecretJokes.text_shift = GmEngineRng.irandom(63)     # update_Dialogue.gml:37 g._UxU_
	_built = 0                              # grow-in from nothing
	_state = St.OPEN0                       # menu_state 0 -> OPEN0 (:30-33)
	_gm_timer = 0
	_press = false
	_ztype = ztype
	_dialogue2 = false                      # gui_state DIALOGUE1 unless open_service
	_dialogue3 = false                      # ... or open_choice
	_actn1 = Callable()
	_service_typed = Callable()
	_lesson_page = Callable()
	_lesson_typed = Callable()
	_lesson_learnt = Callable()
	_lesson_wait = 0
	_hy_page = false                        # plain opens are game-font
	_hy_alt = ""
	_hy_done = false
	_last_gc = GameObj.gcounter1
	_arrow = _source_arrow()
	_load_text(txt)
	show()


## DialogueWindow_Draw.gml:127: `_Arrow` of g.dialogue_source's row in the room's data. Only
## the signs of the town tunnels have one (rm_data_init_Town_A.gml:1391-1526).
func _source_arrow() -> int:
	if not is_inside_tree():
		return -1
	for n in get_tree().get_nodes_in_group("enemies"):
		if n is NPC and (n as NPC)._talking:
			return arrow_of(n)
	return -1


static func arrow_of(n: NPC) -> int:
	var host := n.get_parent()
	if not n.is_sign or not ("spawn_db" in host and "current_room" in host):
		return -1
	var room: Dictionary = host.spawn_db.get("rooms", {}).get(host.current_room, {})
	var rows: Array = room.get("spawns",
		host.spawn_db.get("tiles", {}).get(room.get("tile", ""), {}).get("spawns", []))
	return int(rows[n.spawn_i - 1].get("arrow", -1)) if n.spawn_i in range(1, rows.size() + 1) else -1


## NPC_C tablet open: the Hylian page (skip TOEND, init_data_dialogue:2747)
## plus the translated alternative the BOOK beat swaps in.
func open_tablet(hy_text: String, alt_text: String) -> void:
	open_text(hy_text, "TOEND")
	_hy_page = true
	_hy_alt = alt_text
	queue_redraw()


## A house-door service open (NPC_update_2.gml:22-33 sets gui_state_DIALOGUE2
## before the box runs): the box routes through SUB_STATE_ACTN1, which runs
## `action` (the HEART/MAGIC StatRestore arm, update_Dialogue.gml:590-601) once
## the text has finished (ACTN0 -> ACTN1, :576-579) or on a CLOSE press during
## TALK1 (:346-351). An empty Callable = the saver (ACTN1 -> ACTN2, :627-630).
## `typed` runs with the end of the text, not on a CLOSE press before it.
func open_service(raw: String, action: Callable = Callable(), typed: Callable = Callable()) -> void:
	open_text(raw)
	_dialogue2 = true
	_actn1 = action
	_service_typed = typed


## A spell or skill teacher's box (TYPE_SPELL / TYPE_SKILL, update_Dialogue.gml
## :464-546, :602-626). `on_typed` runs once the text is out and returns
## g.temp_timer1: 0 = an ordinary page. Otherwise the box waits that long, plays
## _GetSpell, and `on_learnt` returns true when the pause menu takes over from it.
## `page` picks [text, skip type] and grants the spell when the window has been
## built (:112-329 -> update_Dialogue_1a.gml:44-110).
func open_lesson(page: Callable, on_typed: Callable, on_learnt: Callable) -> void:
	open_text("")
	_lesson_page = page
	_lesson_typed = on_typed
	_lesson_learnt = on_learnt


## A yes/no offer (gui_state_DIALOGUE3: NPC_B_update.gml:35-39 and
## NPC_D_update.gml:59 overwrite the DIALOGUE1 that NPC_activate_dialogue set,
## in the same step, before the box's first update_Dialogue call). The window
## is ROWS_SHOP tall (CSTR1 :98-101); once the text has typed out, ACTN0 runs
## the cursor (:543-568) and only Pause confirms. The caller reads
## DialogueBox.cursor_option after the box closes: Input.L = YES.
func open_choice(raw: String, skip: String = "CLOSE") -> void:
	open_text(raw, skip)
	_dialogue3 = true


## The Attack press for this step (Main routes it here so the same press can't
## also swing the sword). Consumed by the next tick() -- GM reads
## Input.Attack_pressed inside update_Dialogue (TALK1 :346-365, ACTN2 :666).
func on_press() -> void:
	if _open:
		_press = true


func _load_text(txt: String) -> void:
	_raw = txt
	_pos = 0
	_timer = 0
	_lines_out = PackedStringArray([""])
	_layout()
	queue_redraw()


## GM window rect (update_Dialogue.gml:96-97): drawX = get_menu_x() =
## ((viewXC - 8) >> 4) << 4, +56 when rm_pages_x >= 2 (get_menu_x.gml:1-7);
## drawY = viewYT + Y_BASE. The box is a screen-space Control, so the world
## rect is taken relative to the GM view (GmView.xl / yt). Height =
## cnt_draw_rows << 3 = menu_built_count << 4 (DialogueWindow_Draw.gml:80),
## nothing while it is -1 (:768-775 leave the draw count at 0).
func _layout() -> void:
	var wx := ((GmView.xc() - 8) >> 4) << 4
	if room_pages_x >= 2:
		wx += 56
	_box = Rect2(float(wx - GmView.xl), float(Y_BASE), CLMS * CELL, maxi(_built, 0) * 16)


func is_fully_shown() -> bool:
	return _pos >= _raw.length()


## One update_Dialogue call (update_Dialogue.gml:12-775). Main's gameplay tick
## calls it once per step while the box is open; _physics_process is the
## fallback for steps main did not tick it (keyed on gcounter1, which main
## advances once per gameplay step on exactly the path that runs the box).
func tick() -> void:
	_last_gc = GameObj.gcounter1
	var pressed := _press
	_press = false
	if not _open:
		return
	if _gm_timer > 0:
		_gm_timer -= 1                      # :12-15
	match _state:
		St.OPEN0:                           # :36-65
			_hy_done = false                # HylianText_read = 0 (:62)
			_gm_timer = 0
			_state = St.OPEN1
		St.OPEN1:                           # :66-77
			if _gm_timer > 0:
				return
			if _ztype == ZNONE:             # gui_window_can_draw (:23, :71-74)
				_snd("_OpenGUI")
			_gm_timer = OPEN1_TIMER
			_state = St.CSTR1
		St.CSTR1:                           # :78-111
			if _gm_timer > 0:
				return
			cursor_option = 0                # :83
			_pos = 0
			_timer = 0
			_lines_out = PackedStringArray([""])
			_rows = ROWS_SHOP if _dialogue3 else ROWS   # :98-105
			_built = mini(_built + 1, _rows >> 1)
			_layout()
			if _built >= (_rows >> 1):
				_state = St.DLG_0
		St.DLG_0:                           # :112-329
			if _hy_page and _hy_done:       # update_Dialogue_1a re-pick -> ver 'B'
				_hy_page = false
				_skip = "TOEND"              # 0C 'B'+_DK_SKIP (init_data_dialogue:2748)
				_load_text(_hy_alt)
			if _lesson_page.is_valid():
				var pg: Array = _lesson_page.call()
				_skip = pg[1]
				_load_text(pg[0])
			_timer = DELAY_OPEN             # dg_DIALOGUE_DELAYS[speed, 0] (:326)
			_gm_timer = 0
			_state = St.DLG_1
		St.DLG_1:                           # :330-337
			if _gm_timer > 0:
				return
			_state = St.TALK1
		St.TALK1:
			_talk(pressed)
		St.ACTN0:                           # :459-584
			if _gm_timer > 0:
				return
			if _lesson_typed.is_valid():
				_lesson_wait = _lesson_typed.call()
				_state = St.ACTN1 if _lesson_wait > 0 else St.ACTN2
			elif _dialogue3:
				# :543-568 (gui_state_DIALOGUE3 + TYPE_GAME1..3/SHOP1 — only the
				# NPC_B/NPC_D offers open a DIALOGUE3 box). Stays in ACTN0 until
				# Pause; Attack does nothing here.
				_choice_step()
			elif _hy_page and not _hy_done and _hy_alt != "" and (Player.items & 1024):
				_hy_done = true             # HylianText_read = 1
				_snd("_WalkWater02")        # aud_play_AdvanceDialogue.gml:1-3
				_snd("_CursorSpellMenu")
				_snd("_CursorSpellMenu")
				_gm_timer = HYLIAN_TIMER
				_state = St.CSTR1
			elif _dialogue2:
				_state = St.ACTN1           # gui_state_DIALOGUE2 (:576-579)
			else:
				_state = St.ACTN2           # gui_state_DIALOGUE1 (:580-583)
		St.ACTN1:                           # :585-631
			if _gm_timer > 0:
				return
			if _lesson_wait > 0:            # :604-607
				_lesson_wait -= 1
				if _lesson_wait == 0:
					_lesson_wait = -1       # the jingle comes a call later
				return
			if _lesson_wait < 0:            # :608-625
				_lesson_wait = 0
				_snd("_GetSpell")
				if _lesson_learnt.is_valid() and _lesson_learnt.call():
					shut()                  # straight into the pause menu, no closing sound
					return
			if _actn1.is_valid():
				_actn1.call()               # HEART/MAGIC StatRestore arm (:590-601)
			_state = St.ACTN2               # :600, :627-630
		St.ACTN2:                           # :632-671
			if _gm_timer > 0:
				return
			if _ztype == ZLDA1:             # :637-641
				_state = St.CLOS0
				return
			if _typed_flag and not pressed:
				return                      # :666-669
			_state = St.CLOS0               # :670
		St.CLOS0:                           # :672-678
			if _gm_timer > 0:
				return
			_state = St.DSTR1
		St.DSTR1:                           # :679-689
			if _gm_timer > 0:
				return
			_built -= 1
			_layout()
			if _built < 0:
				_state = St.CLOS1
		St.CLOS1:                           # :690-766
			if _gm_timer > 0:
				return
			close()
			return
	queue_redraw()


## SUB_STATE_TALK1 (update_Dialogue.gml:338-458).
func _talk(pressed: bool) -> void:
	if _gm_timer > 0:
		return
	_typed_flag = false                     # g._0766 = 0 (:343)
	var skip := _skip
	if pressed and skip == "CLOSE":
		# :346-357 -> ACTN1 (DIALOGUE2) / ACTN2 with _0766 = 0: ACTN2 then
		# starts the close on its next call without waiting for a press
		_state = St.ACTN1 if _dialogue2 else St.ACTN2
		return
	if _timer > 0 and (not pressed or skip == "NONE"):
		_timer -= 1                         # :358-365
		return
	_typed_flag = true                      # g._0766 = 1 (:366)
	if _pos < _raw.length():
		if skip == "TOEND" and pressed and _pos > 0:
			reveal_all()                    # _C3: type to the end, no delay/sound (:370, :378-381, :412)
			return
		var ch := _type_step()
		if _ztype == ZLDA1:                 # :414-425
			_timer = 0 if ch == " " else DELAY_ZLDA1
			return
		if ch == "<":
			_timer = DELAY_LINE1            # row 2 (:426-429)
		elif ch == ">":
			_timer = DELAY_LINE2            # row 3 (:430-433)
		elif _ztype == ZLDA2:
			_timer = DELAY_ZLDA2            # :434-437
		else:
			_timer = DELAY_CHAR             # row 1 (:438-441)
		# _TypeChar unless a Zelda type (writ_snd = 0, :24) or the last char
		# processed was a blank (:442-445)
		if _ztype == ZNONE and ch != "_":
			_snd("_TypeChar")
		return
	if _ztype == ZLDA1:
		return                              # ZLDA1 stays in TALK1 (:449-452)
	if _service_typed.is_valid():
		_service_typed.call()               # :453-456
	_state = St.ACTN0                       # :457


## SUB_STATE_ACTN0 under gui_state_DIALOGUE3 (update_Dialogue.gml:545-567),
## once per call after the `timer` gate. Input is read here like GM reads
## Input inside update_Dialogue: Pause_pressed = GameInput.pause_pressed,
## heldH = the held R|L pair (Input_update2b.gml:3-14).
func _choice_step() -> void:
	if _bit_count(cursor_option & 3) != 1:
		cursor_option = GameInput.L                   # :545-548
	if GameInput.pause_pressed:
		_snd("_CursorFileSelect")                    # :551
		_gm_timer = CHOICE_CLOSE_TIMER               # :552
		_state = St.CLOS0                            # :553
		return
	if _tmr_cursor > 0:
		_tmr_cursor -= 1                             # :557-560
	var held_h := GameInput.held & (GameInput.R | GameInput.L)
	if held_h != 0 and held_h != cursor_option and _tmr_cursor == 0:
		cursor_option ^= 3                           # :563
		_tmr_cursor = CURSOR_REPEAT                  # :564
		_snd("_CursorSpellMenu")                     # :565


static func _bit_count(v: int) -> int:
	var n := 0
	while v != 0:
		n += v & 1
		v >>= 1
	return n


## Type one step (update_Dialogue.gml:382-411): one char, or one char plus the
## run of '_' blanks that follows a blank. Returns the LAST char processed.
func _type_step() -> String:
	var ch := _raw[_pos]
	_pos += 1
	_put(ch)
	if ch == "_":
		while _pos < _raw.length() and _raw[_pos] == "_":
			ch = _raw[_pos]
			_pos += 1
			_put(ch)
	return ch


## Write one processed char: line ends open the next line, blanks draw as
## spaces (update_Dialogue.gml:393-410).
func _put(ch: String) -> void:
	if ch == "<" or ch == ">":
		if _lines_out.size() < MAX_LINES:
			_lines_out.append("")
	elif ch == "_":
		_lines_out[_lines_out.size() - 1] += " "
	else:
		_lines_out[_lines_out.size() - 1] += ch


## Type the rest of the page in one call (_C3, update_Dialogue.gml:370-381):
## silent, and add_char_tmr is left as it was.
func reveal_all() -> void:
	while _pos < _raw.length():
		_put(_raw[_pos])
		_pos += 1
	queue_redraw()


## SUB_STATE_CLOS1 (update_Dialogue.gml:744-765): the GUI sound again, then the
## box, the PC lock and gui_state end. Also the immediate close for callers
## that jump straight to CLOS1 / tear the box down (room change).
func close() -> void:
	if _open and _ztype == ZNONE:
		_snd("_OpenGUI")                    # CLOS1 replays the GUI sound (:744-747)
	shut()


## The box without a sound: g_Room_End.gml:13-39, and a lesson's end.
func shut() -> void:
	_open = false
	_built = 0
	_dialogue2 = false
	_dialogue3 = false                      # gui_state = gui_state_NONE (:765)
	_rows = ROWS
	_actn1 = Callable()
	is_open = false
	_line = ""
	_press = false
	hide()


static func talk_line() -> String:
	return _line if is_open else ""


func _snd(theme: String) -> void:
	snd_log.append(theme)
	GameAudio.play(theme, self)


## Fallback driver: tick once per gameplay step that main did not already tick
## (GameObj.gcounter1 advances exactly once per side-scroll gameplay step,
## after the pause/quit/DEL/room-change gates -- main.gd _tick_side_scroll).
func _physics_process(_dt: float) -> void:
	if _open and GameObj.gcounter1 != _last_gc:
		tick()


## Render frames are visual only: redraw, never advance (GM draws the window
## every frame from the state update_Dialogue left).
func _process(_dt: float) -> void:
	if _open:
		queue_redraw()


## DialogueWindow_Draw.gml:96-123 text origin: TEXT_Y_OFF adjusted by the line
## count set at DLG_0 (update_Dialogue.gml:303-325): 4 lines -4, 3 lines +2,
## else +4. dlg_line_cnt = 1 + count('<') + count('>').
func _text_y_off() -> int:
	var cnt := 1 + _raw.count("<") + _raw.count(">")
	if cnt == MAX_LINES:
		return TEXT_OFF - 4
	if cnt == MAX_LINES - 1:
		return TEXT_OFF + 2
	return TEXT_OFF + 4


func _draw() -> void:
	if _built <= 0:
		return
	if _ztype == ZNONE:
		# DialogueWindow_Draw.gml:79-93: a fill in background_colour, the flash of a spell
		# too, and the upper rows of the whole frame, so its lower edge comes last
		draw_rect(_box, RenderingServer.get_default_clear_color())
		var ts := Palette.recolored(Palette.MENU_TILES, Palette.GUI1)
		for row in _built << 1:
			for clm in CLMS:
				var t := frame_tile(clm, row, _dialogue3)
				if t >= 0:
					draw_texture_rect_region(ts, Rect2(_box.position + Vector2(clm, row) * CELL,
						Vector2(CELL, CELL)), Rect2(t << 3, 16, CELL, CELL))
	# YES / NO + cursor (DialogueWindow_Draw.gml:158-175): only under
	# DIALOGUE3, at the full ROWS_SHOP height, once the text has typed out.
	if _dialogue3 and (_built << 1) == _rows and _pos >= _raw.length():
		var yy := _box.position.y + float((_rows << 3) - 16)
		UIFont.draw(self, _box.position.x + ACCEPT_X, yy, TEXT_ACCEPT, WHITE)
		UIFont.draw(self, _box.position.x + DECLIN_X, yy, TEXT_DECLIN, WHITE)
		var cx := (CURSOR_X_R if cursor_option == GameInput.R else CURSOR_X_L) - 1
		if _arrow_tex == null:
			_arrow_tex = load("res://assets/ui/spr_Menu_Selector_arrow_1a_0.png")
		if _arrow_tex != null:
			draw_texture(_arrow_tex, Vector2(_box.position.x + cx, yy))
	# text draws once writ_char_pos > 0 and _SECTIONS > 1; _LINES =
	# min(writ_line_idx + 1, _SECTIONS - 1) so the shrink clips it
	# (DialogueWindow_Draw.gml:96-100)
	if _pos <= 0 or _built <= 1:
		return
	var y := _box.position.y + float(_text_y_off())
	var x := _box.position.x + float(TEXT_OFF)
	var view_xl := GmView.xl
	var view_yt := GmView.yt
	var full := _raw.replace(">", "<").split("<")
	for i in mini(_lines_out.size(), _built - 1):
		var lx := x
		var ly := y
		if _ztype == ZLDA2:
			# _Z2 (Draw.gml:98-117): centred on rm_w_ = (pages_x << 8) >> 1 by the
			# FULL line length; y = ((viewYC >> 3) << 3) - 24 + 4
			var rm_w_half := (room_pages_x << 8) >> 1
			var seg_len: int = str(full[i]).length() if i < full.size() else 0
			lx = float(rm_w_half - ((seg_len << 3) >> 1) - view_xl)
			ly = float((((GmView.yc() >> 3) << 3) - 24 + 4) - view_yt + (i << 4))
		_draw_line(lx, ly, str(_lines_out[i]))
		y += LINE_H
	if arrow_shown():                    # :125-157
		draw_set_transform_matrix(arrow_pose(_arrow).translated(
			_box.position + Vector2(int(_box.size.x) >> 1, _box.size.y - 14)))
		draw_texture(Palette.recolored(SIGN_ARROW, Palette.GUI1), Vector2(-4, -4))
		draw_set_transform_matrix(Transform2D.IDENTITY)


## The frame's tile at a cell, 0 horizontal, 1 vertical, 2 corner (g.dl_MenuFrame_TSRC), -1
## none: TSRC_DATA1 in the first and the last row, and in the shop frame at row ROWS_DEF - 1;
## TSRC_DATA2 in the others (DialogueWindow_Draw.gml:49-73, DialogueWindow_Create.gml:135-141).
static func frame_tile(clm: int, row: int, shop: bool) -> int:
	var side := clm == 0 or clm == CLMS - 1
	if row == 0 or row == (ROWS_SHOP if shop else ROWS) - 1 or row == ROWS - 1:
		return 2 if side else 0
	return 1 if side else -1


## DialogueWindow_Draw.gml:125-128: the window is whole and its text is out.
func arrow_shown() -> bool:
	return _arrow >= 0 and (_built << 1) == _rows and _pos >= _raw.length()


## DialogueWindow_Draw.gml:132-155: mirrored first (2 up-down, 3 left-right), then turned
## against the clock by 90 degrees a step. 0 points right, 2 left with its shadow still below.
static func arrow_pose(v: int) -> Transform2D:
	v &= 3
	return Transform2D(-v * PI / 2.0, Vector2(-1 if v == 3 else 1, -1 if v == 2 else 1),
		0.0, Vector2.ZERO)


## One text line: the game font, or (for the tablet's untranslated page) the
## Hyrulian sprite-font -- same 53-glyph charset order as UIFont, the glyphs'
## baked white+blue drawn unmodulated (GM draws sprite fonts with c_white).
func _draw_line(x: float, y: float, line: String) -> void:
	if not _hy_page:
		UIFont.draw(self, x, y, line, WHITE)
		return
	var up := line.to_upper()
	for i in up.length():
		var idx := UIFont.CHARSET.find(up[i])
		if idx > 0:                          # 0 = space; -1 = unknown
			var g := _hy_glyph(idx)
			if g != null:
				draw_texture(g, Vector2(x + i * UIFont.GLYPH_W, y))


static func _hy_glyph(idx: int) -> Texture2D:
	if not _hy_glyphs.has(idx):
		var p := "res://assets/ui/font_hy/g%02d.png" % idx
		_hy_glyphs[idx] = load(p) if ResourceLoader.exists(p) else null
	return _hy_glyphs[idx]
