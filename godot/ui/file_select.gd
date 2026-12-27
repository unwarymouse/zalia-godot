class_name FileSelect
extends Control
## GM rmB_FileSelect (W4 title lane) — MAIN slot select / REGISTER name entry /
## ELIMINATE, plus the NextLife hand-off for a picked slot (GM room_goto_(5)).
##
## Sources (ZALiA-src/scripts): FileSelect_Create.gml (states :35-43, char
## table :77-99, layout :104-326, cues :359-383, sounds :388-393),
## FileSelect_Step.gml (input map :16-36, NULL->state :71-123, timer :129-132,
## slot->NextLife :138-238, cover cues :245-258, state dispatch :272-317,
## fairy udp :340-416), FileSelect_Main_update/Register_update/
## Eliminate_update.gml, FileSelect_cursor_move.gml, FS_cursor_char_move.gml,
## FileSelect_Draw.gml, FileSelect_build_surfaces(_1).gml, FileSelect_udp.gml,
## FS_set_stats.gml, NextLifeScreen_Create/Step.gml, g_Room_Start.gml:510-537.
##
## The REGISTER page's RANDO row opens the FileSelectRando editor
## (file_select_rando.gd); the MAIN page shows a file's settings (rando_info.gd);
## DONE snapshots `_Save_File_Settings` + both quests' seeds into
## the slot and runs the generator (FileSelect_register_file.gml). The
## "ZELDA"-name registration stays a REAL quest-2 entry (task #198;
## register_file:25-28 — overridden by START QUEST when rando is on, :20-28).
##
## Input (FileSelect_Step:16-37): start = Pause, select = Magic, a = Jump, b = the pad's B
## (Other1).

# --- states (Create:35-43) ---
enum { STATE_NULL = 0, STATE_MAIN = 1, STATE_REGISTER = 2, STATE_RANDO = 3,
	STATE_ELIMINATE = 4 }

const SAVE_FILE_MAX := 3             # ZALiA.project.gmx macro

# --- cue table (Create:359-383) ---
const CUE_CHANGE_STATE_0A := 8       # TitleScreen -> FileSelect
const CUE_CHANGE_STATE_1A := 4       # Main -> Register
const CUE_CHANGE_STATE_1B := 13      # Register -> Main
const CUE_CHANGE_STATE_2A := 5       # Main -> Elimination
const CUE_CHANGE_STATE_3A := 4       # Elimination -> Register
const CUE_COVER_STOP_0A := 9
const CUE_COVER_STOP_1A := 5
const CUE_COVER_STOP_1B := 14
const CUE_COVER_STOP_2A := 6
const CUE_COVER_STOP_3A := 5
const CUE_COVER_START_1A := 2
const CUE_COVER_START_1B := 10
const CUE_COVER_START_2A := 2
const CUE_COVER_START_3A := 2
const CUE_CHANGE_ROOM := 8           # slot picked -> rmB_NextLife

# --- char table (Create:77-99): 28 letters + 5 '?' pad + "0123456789 " = 44 ---
const CHAR_NULL := "?"
const CHAR_TABLE := "ABCDEFGHIJKLMNOPQRSTUVWXYZ-." + "?????" + "0123456789 "
const CHAR_CLMS := 11                # CharTable_Text_CLMS
const CHAR_ROWS := 4
const CHAR_ROW_TEXT := ["A B C D E F G H I J K", "L M N O P Q R S T U V",
	"W X Y Z - .", "0 1 2 3 4 5 6 7 8 9"]
const NAME_LIMIT := 8                # SAVE_NAME_CHAR_LIMIT

# --- layout (Create:104-326; view centre (240,135) = GM VIEW_W_WD_/VIEW_H_WD_) ---
const XL := 128                      # Area1_XL = 240 - (28*8)/2
const YT := 32                       # "S E L E C T" row (Create:151-157)
const FRAME_CLMS := 28               # Main_CLMS $1C
const FRAME_ROWS := 20               # Frame_ROWS (Create:138-146)
const FRAME_YT := YT + 8
const SLOT_PAD := 24                 # SAVE_FILE_PAD $18
const FAIRY_X1 := XL + 16            # 144
const FAIRY_Y1 := YT + 48 + 1        # 81
const DOLL_X1 := FAIRY_X1 + 8        # 152
const DOLL_Y1 := YT + 40             # 72
const QUEST_X := DOLL_X1 + 8         # 160
const QUEST_Y := YT + 48             # 80
const NAME_X1 := QUEST_X + 8         # 168
const NAME_Y1 := YT + 40             # 72
const DEATHS_X := NAME_X1 + 8        # 176
const DEATHS_Y := YT + 48            # 80
const LEVELS_X := FAIRY_X1 + 96      # 240
const LEVELS_Y := YT + 40            # 72
const LEVELS_X_OFF := 32
# REGISTER/ELIMINATE positions (Create:237-277: FAIRY_X2 etc.)
const FAIRY_X2 := 184
const FAIRY_Y2 := YT + 24 + 4 + 1    # 61
const DOLL_X2 := FAIRY_X2 + 8        # 192
const DOLL_Y2 := YT + 16 + 4         # 52
const NAME_X2 := DOLL_X2 + 16        # 208 (QUEST_X2 + 8)
const NAME_Y2 := YT + 24             # 56
const RANDO_TEXT_Y := 130            # REGISTER_RANDO_TEXT_YT (Create:196-201)
## The rows of REGISTER under the names. ADVENTURE and DIFFICULTY are the port's own, around RANDO of the original,
## which keeps its place; DONE is 10 px lower than there (_Y2(152) + RandoOptions_YOFF1(-6)).
const ROW_ADVENTURE := SAVE_FILE_MAX
const ROW_RANDO := SAVE_FILE_MAX + 1
const ROW_DIFFICULTY := SAVE_FILE_MAX + 2
const ROW_DONE := SAVE_FILE_MAX + 3
const ADVENTURE_Y := RANDO_TEXT_Y - 13
const ADVENTURE_LETTERS := 22                # of its title: as many fit beside the word
const ADVENTURE_TEXT := "START: CHOOSE ANOTHER ONE{{EACH HAS ITS OWN SAVED GAMES"
const NO_ADVENTURE_TEXT := "THERE IS NO OTHER ONE YET{{UNPACK ONE INTO THE FOLDER MODS"
const FIXED_ADVENTURE_TEXT := "THIS START IS FOR THIS ONE ONLY{{START THE GAME BY ITSELF TO CHOOSE ANOTHER ONE"      # ModInfo.fixed
const DIFFICULTY_Y := RANDO_TEXT_Y + 13
const DONE_Y_REGISTER := 146 + 10
const DIFFICULTY_TEXT := ("NORMAL: THE GAME AS IT IS{{HARD:{-MORE AND STRONGER ENEMIES{-ONE LIFE: A DEATH IS A GAME OVER"
	+ "{-HALF THE XP FROM KILLS{-BOSSES HEAL AND CALL HELPERS{-GUARDS BEFORE PALACE ITEMS"
	+ "{-DOLLS AND CRYSTALS FILL HP AND MP, A DOLL GIVES 1000 XP, A CRYSTAL NONE")
const RANDO_YOFF1 := -16              # names, dolls and title on the RANDO pages (Create_Rando)
const DONE_Y_ELIMINATE := 130        # _Y2 = _Y1(136) - 6 (build_surfaces_1:49-52)
const CURSOR_NAME_X1 := NAME_X2      # 208
const CURSOR_NAME_Y1 := YT + 24      # 56
const CURSOR_CHAR_X1 := XL + 16 + 8  # 152 (Create:312-313)
const CURSOR_CHAR_Y1 := 168          # Create:315-321 (see W4 derivation)
const CHAR_WIN_XL := 136             # (240 - 25*8/2) grid-snapped (bs_1:133-134)
const CHAR_WIN_YT := 168             # _Y3 (bs_1:53-54)
const CHAR_WIN_YT_ELIMINATE := 152   # _Y3 of the ELIMINATE surface (bs_1:49-54)
const CHAR_WIN_CLMS := 25            # CharTable_Window_CLMS (Create:83-86)
const CHAR_TEXT_X := CHAR_WIN_XL + 16
const CURSOR_SIZE := 8

# --- NextLife (NextLifeScreen_Create.gml:13-19) ---
const NL_COUNTER1_START := 2
const NL_SHOW_INFO_CUE := 5
const NL_SHOW_LINK_CUE := 6
const NL_ROOM_CHANGE_CUE := 121      # $79
const STARTING_LIVES := 3            # g_Create.gml:3061

# --- colors ---
const C_BLK1 := Color("#010101")
const C_WHT1 := Color("#FCFCFC")     # PAL_GUI1 W slot (p_init.gml:1202)
const C_GRY1 := Color("#BCBCBC")     # PAL_GUI2 W slot (p_init.gml:1203/124)
const C_ORG2 := Color("#FC9838")     # blink cursors (Draw:172-173; p_init:160)

## In place of the name of a file nobody can read (the port's own). Such a slot is taken: it
## can be erased, but neither played nor registered.
const DAMAGED := "DAMAGED "

# menu frame tsrc (g_Create.gml:2136-2138): $20 hbar / $21 vbar / $22 corner
const FRAME_TSRC := [0x20, 0x21, 0x22]

var build_visuals := true            # probes: logic only

# --- runtime state ---
var state := STATE_NULL
var state_pending := STATE_MAIN
var state_previous := STATE_NULL
var counter1 := 0                    # local g.counter1
var timer1 := 0.0                    # frames until the entry cover lifts whatever counter1 says
var _step_usec := 0
var timer := 0xFF                    # Create:499
var covered := true
var cue_cover_start := -1
var cue_cover_stop := CUE_COVER_STOP_0A
var cue_change_state := CUE_CHANGE_STATE_0A

## The RANDO settings editor. Its settings go back to their defaults outside REGISTER and
## RANDO (FileSelect_Step.gml:72-76); its seeds live as long as the room.
var rando := FileSelectRando.new()
var save_num_selected := 0

var main_cursor := 0
var register_cursor := 0
var eliminate_cursor := 0
var register_file_num := 1
var _refused: Array = []             # slots whose file could not be written
var char_cursor := 0                 # CharTable_cursor_char
var name_pos := 0                    # REGISTER_new_save_file_name
var fairy_frame := 0                 # sprites_fairy_idx

var names: Array[String] = []        # f.dl_save_names
var cards: Array = []                # FS_set_stats rows
var registered: Array = []           # dl_save_file_registered, renewed with the state
var rando_infos: Array = []          # the settings of each file with a panel, else {}

# NextLife hand-off
var nl_active := false
var nl_counter1 := 0
var run_ready := false               # main consumes: boot the run
var adventures_wanted := false       # main consumes: the page of adventures, over this one
var _adventure_text := ""            # what the row ADVENTURE says while the cursor is on it
var _say_b := false                  # SELECT names the button for the page of adventures

# gui_tmr_cursor_v (16-then-7)
# select (Shift) edge

static var _tex := {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Room entry (FileSelect_Room_Start.gml): starts covered, MAIN pending, counter1 zeroed.
func open() -> void:
	_step_usec = Time.get_ticks_usec()
	state = STATE_NULL
	state_pending = STATE_MAIN
	state_previous = STATE_NULL
	counter1 = 0
	timer = 0xFF
	covered = true
	cue_cover_start = -1
	cue_cover_stop = CUE_COVER_STOP_0A
	cue_change_state = CUE_CHANGE_STATE_0A
	timer1 = cue_cover_stop          # Room_Start:176
	save_num_selected = 0
	nl_active = false
	run_ready = false
	_refresh_slots()
	registered = _created()
	# dm_RandoSeeds hydration (FileSelect_Create:257-275 / Room_Start:49-67,
	# #217 audit F1): every room entry re-derives the session seed map — a
	# CREATED slot loads its saved seeds (:56-61; the q1 default is the fresh
	# roll and the q2 default is q1's RESOLVED value — the GM chained-default
	# quirk, NOT ^$FFFFFFFF); an UNCREATED slot gets a FRESH random roll
	# (Rando_get_new_seed -> change_rando_seed) so no stale seed survives.
	# GM also persists the fresh roll into the uncreated file (:24-25) but
	# overwrites it with a new roll every room start, so the port keeps its
	# register-time-only persistence dialect (recorded).
	rando.seeds.clear()
	for i in SAVE_FILE_MAX:
		var n := i + 1
		var fresh := FileSelectRando.new_seed()
		if cards[i].created:
			var saved := SaveGame.slot_seeds(n)
			var s1 := int(saved.get(1, fresh))
			var s2 := int(saved.get(2, s1))
			rando.seeds[rando.seed_key(n, 1)] = s1 & 0xFFFFFFFF
			rando.seeds[rando.seed_key(n, 2)] = s2 & 0xFFFFFFFF
		else:
			rando.change_seed(n, fresh)


func _refresh_slots(with_names := true) -> void:
	cards = []
	rando_infos = []
	if with_names:
		names = []
	for i in SAVE_FILE_MAX:
		var c := SaveGame.read_slot_card(i + 1)
		cards.append(c)
		rando_infos.append(RandoInfo.settings_of(i + 1))
		if with_names:
			names.append(DAMAGED if c.damaged else str(c.name))


# ======================= pure logic (probe-pinned) =========================

## FS_cursor_char_move.gml: +-1 / +-11, '?' pad repeats the SAME step up to 5
## more times, then wrap mod 44 (:13-29).
static func char_move(cursor: int, diff: int) -> int:
	cursor += diff
	var L := CHAR_TABLE.length()     # 44
	if cursor >= 0 and cursor < L and CHAR_TABLE[cursor] == CHAR_NULL:
		for i in 5:
			cursor += diff
			if cursor < 0 or cursor >= L or CHAR_TABLE[cursor] != CHAR_NULL:
				break
	if cursor < 0:
		cursor += L
	if cursor >= L:
		cursor -= L
	return cursor


## Register_update.gml:42-45: delete+insert at pos (1-based in GM).
static func write_char(name: String, pos: int, ch: String) -> String:
	var n := name
	while n.length() < NAME_LIMIT:
		n += " "
	return n.substr(0, pos) + ch + n.substr(pos + 1)


## FileSelect_cursor_move.gml case State_MAIN (:11-53): skip unregistered
## slots; REGISTER (3) only when a free slot exists; ELIMINATE (4) only when
## any slot is registered. `taken`: the slots with a file, a damaged one too.
static func cursor_move_main(cursor: int, dir: int, created: Array, taken := created) -> int:
	var count := SAVE_FILE_MAX + 2
	for i in count:
		cursor = posmod(cursor + dir, count)
		if cursor < SAVE_FILE_MAX:
			if created[cursor]:
				break
		elif cursor == SAVE_FILE_MAX:            # REGISTER
			var any_free := false
			for j in SAVE_FILE_MAX:
				if not taken[j]:
					any_free = true
					break
			if any_free:
				break
		else:                                    # ELIMINATE
			var any_created := false
			for j in SAVE_FILE_MAX:
				if taken[j]:
					any_created = true
					break
			if any_created:
				break
	return cursor


## cursor_move case State_REGISTER (:65-79): stops on the rows below the names (>=3) or the
## one name row == register_file_num.
static func cursor_move_register(cursor: int, dir: int, file_num: int) -> int:
	var count := ROW_DONE + 1
	for i in count:
		cursor = posmod(cursor + dir, count)
		if cursor >= SAVE_FILE_MAX or cursor + 1 == file_num:
			break
	return cursor


## cursor_move case State_ELIMINATE (:90-104): stops on DONE (>=3) or a
## registered slot.
static func cursor_move_eliminate(cursor: int, dir: int, created: Array) -> int:
	var count := SAVE_FILE_MAX + 1
	for i in count:
		cursor = posmod(cursor + dir, count)
		if cursor >= SAVE_FILE_MAX or created[cursor]:
			break
	return cursor


## FileSelect_register_file.gml:25-28 — the quest-2 entry: "ZELDA" somewhere
## in the name and every other char a space -> init_new_save_file(file, 2).
static func quest_for_name(name8: String) -> int:
	if "ZELDA" in name8 and name8.count(" ") == name8.length() - 5:
		return 2
	return 1


# ============================ per-frame ====================================

func tick() -> void:
	var now := Time.get_ticks_usec()
	step((now - _step_usec) * 60 / 1000000.0)
	_step_usec = now


## Step.gml:45-65: timer1 counts real time, in frames. When the room took long to load it
## runs out before counter1 is at its cues; the cover lifts and MAIN starts at once.
func _entry_timer(frames: float) -> void:
	if timer1 <= 0.0:
		return
	timer1 -= frames
	if timer1 > 0.0:
		return
	timer1 = 0.0
	if covered:
		covered = false
		cue_cover_stop = -1
		if state == STATE_NULL and state_pending == STATE_MAIN:
			cue_change_state = counter1


## One frame; `frames` is global.delta_multiplier, how many frames long the last one was.
func step(frames := 1.0) -> void:
	# g steps before FileSelect and NextLifeScreen (g_Step -> update_game_timers.gml:57)
	if nl_active:
		_tick_nextlife()
		if build_visuals:
			queue_redraw()
		return

	counter1 = (counter1 + 1) & 255
	_entry_timer(frames)

	# NULL -> pending state at the change cue (Step:71-123)
	if state == STATE_NULL and counter1 == cue_change_state:
		state = state_pending
		name_pos = 0
		char_cursor = 0
		cue_change_state = -1
		# a name being typed lives through a visit to the RANDO pages (Step:49-56)
		_refresh_slots(state_previous != STATE_RANDO and state_pending != STATE_RANDO)
		registered = _created()
		if state != STATE_REGISTER and state != STATE_RANDO:     # Step:72-76
			rando.init_settings()
		match state:
			STATE_MAIN:
				main_cursor = SAVE_FILE_MAX + 2 - 1
				main_cursor = cursor_move_main(main_cursor, 1, _created(), _taken())
				_say_b = not false in _taken() and AdventureSelect.can_open()
			STATE_REGISTER:
				register_cursor = ROW_DONE
				register_cursor = cursor_move_register(register_cursor, 1, register_file_num)
			STATE_ELIMINATE:
				eliminate_cursor = SAVE_FILE_MAX + 1 - 1
				eliminate_cursor = cursor_move_eliminate(eliminate_cursor, 1, _taken())

	if state != STATE_NULL:
		timer = (timer + 1) & 0xFF

	# slot picked -> NextLife (Step:138-238; room_goto_(rmB_NextLife))
	if save_num_selected != 0 and counter1 == CUE_CHANGE_ROOM:
		_begin_nextlife()
		if build_visuals:
			queue_redraw()
		return

	# cover cues (Step:245-258)
	if not covered and counter1 == cue_cover_start:
		covered = true
		cue_cover_start = -1
	if covered and counter1 == cue_cover_stop:
		covered = false
		cue_cover_stop = -1
		timer1 = 0.0

	# state updates only while uncovered (Step:272-317)
	if not covered and state != STATE_NULL:
		match state:
			STATE_MAIN:
				_main_update()
			STATE_REGISTER:
				_register_update()
			STATE_RANDO:
				# until its MAIN page is left (RandoStateMAIN_update.gml:3-13)
				if not rando.tick(self):
					cue_change_state = CUE_CHANGE_STATE_1A
					cue_cover_start = CUE_COVER_START_1A
					cue_cover_stop = CUE_COVER_STOP_1A
					counter1 = 0
					state_previous = STATE_RANDO
					state_pending = STATE_REGISTER
					state = STATE_NULL
			STATE_ELIMINATE:
				_eliminate_update()

	# fairy blink (Step:340-343)
	if state != STATE_NULL and (timer & 3) == 0:
		fairy_frame = 1 - fairy_frame

	if build_visuals:
		queue_redraw()


func _created() -> Array:
	var out := []
	for c in cards:
		out.append(bool(c.created))
	return out


## The slots with a file, readable or not
func _taken() -> Array:
	var out := []
	for c in cards:
		out.append(bool(c.created) or bool(c.damaged))
	return out


## FileSelect_Main_update.gml.
func _main_update() -> void:
	var dir := _cursor_v_dir()
	if dir == 0 and GameInput.magic_pressed:
		dir = 1
	if dir != 0:
		main_cursor = cursor_move_main(main_cursor, dir, _created(), _taken())
		name_pos = 0
		_sfx("_CursorFileSelect")
		return
	if GameInput.pause_pressed:
		if main_cursor < SAVE_FILE_MAX:          # play this slot (:34-64)
			if not SaveGame.read_slot_card(main_cursor + 1).created:
				_refresh_slots()                 # it cannot be read any more
				return
			SaveGame.current_slot = main_cursor + 1
			SaveGame.load_save()                 # set_save_props_def + file_load
			save_num_selected = main_cursor + 1
			cue_change_state = -1
			counter1 = 0
			state_previous = STATE_MAIN
			state = STATE_NULL
		elif main_cursor == SAVE_FILE_MAX:       # -> REGISTER (:65-96)
			rando.init_settings()
			rando.cursors[FileSelectRando.ST_MAIN] = 0
			register_file_num = maxi(_free_slot(), 1)
			register_cursor = register_file_num - 1
			cue_change_state = CUE_CHANGE_STATE_1A
			cue_cover_start = CUE_COVER_START_1A
			cue_cover_stop = CUE_COVER_STOP_1A
			counter1 = 0
			state_previous = STATE_MAIN
			state_pending = STATE_REGISTER
			state = STATE_NULL
		else:                                    # -> ELIMINATE (:97-107)
			cue_change_state = CUE_CHANGE_STATE_2A
			cue_cover_start = CUE_COVER_START_2A
			cue_cover_stop = CUE_COVER_STOP_2A
			counter1 = 0
			state_previous = STATE_MAIN
			state_pending = STATE_ELIMINATE
			state = STATE_NULL


## The first slot without a file (Main_update:70-78), 0 = none. One that could not be written
## is only offered when there is no other.
func _free_slot() -> int:
	var refused := 0
	var taken := _taken()
	for i in SAVE_FILE_MAX:
		if not taken[i]:
			if i + 1 not in _refused:
				return i + 1
			if refused == 0:
				refused = i + 1
	return refused


## FileSelect_Register_update.gml.
func _register_update() -> void:
	var dir := 0
	if register_cursor >= SAVE_FILE_MAX:         # rows below the names (:15-20)
		dir = _cursor_v_dir()
	if dir == 0 and GameInput.magic_pressed:
		dir = 1
	if dir != 0:
		register_cursor = cursor_move_register(register_cursor, dir, register_file_num)
		if register_cursor == ROW_ADVENTURE:
			_adventure_text = FIXED_ADVENTURE_TEXT if ModInfo.fixed else ADVENTURE_TEXT if AdventureSelect.can_open() else NO_ADVENTURE_TEXT
		_sfx("_CursorFileSelect")                # CURSOR_SOUND_THEME2
		return
	if register_cursor < SAVE_FILE_MAX:          # the name row (:32-55)
		var confirm := GameInput.jump_pressed or GameInput.pause_pressed
		if confirm or GameInput.other1_pressed:
			if confirm:                          # write + advance; B = advance only
				var idx := register_file_num - 1
				names[idx] = write_char(names[idx], name_pos, CHAR_TABLE[char_cursor])
			name_pos = (name_pos + 1) % NAME_LIMIT
			_sfx("_ChooseChar")
		elif GameInput.pressed & (GameInput.R | GameInput.L | GameInput.D | GameInput.U):
			var diff := 0
			if GameInput.pressed & GameInput.U:
				diff = -CHAR_CLMS
			elif GameInput.pressed & GameInput.R:
				diff = 1
			elif GameInput.pressed & GameInput.D:
				diff = CHAR_CLMS
			elif GameInput.pressed & GameInput.L:
				diff = -1
			char_cursor = char_move(char_cursor, diff)
			_sfx("_CursorRegisterName")
	elif register_cursor == ROW_ADVENTURE:
		if (GameInput.pause_pressed or GameInput.jump_pressed) and AdventureSelect.can_open():
			_sfx(FileSelectRando.SND_CONFIRM)
			adventures_wanted = true
	elif register_cursor == ROW_RANDO:           # (:56-71)
		if GameInput.pause_pressed:
			rando.file_num = register_file_num
			rando.state = FileSelectRando.ST_MAIN
			rando.cursors[FileSelectRando.ST_MAIN] = 0
			_sfx(FileSelectRando.SND_CONFIRM)
			cue_change_state = CUE_CHANGE_STATE_1B
			cue_cover_start = CUE_COVER_START_1B
			cue_cover_stop = CUE_COVER_STOP_1B
			counter1 = 0
			state_pending = STATE_RANDO
			state = STATE_NULL
	elif register_cursor == ROW_DIFFICULTY:
		if GameInput.pause_pressed or GameInput.jump_pressed or GameInput.pressed & (GameInput.L | GameInput.R):
			rando.s[HardMode.SETTING] = 1 - int(rando.s[HardMode.SETTING])
			_sfx(FileSelectRando.SND_CONFIRM)
	else:                                        # DONE (:72-108)
		if GameInput.pause_pressed:
			if not _taken()[register_file_num - 1]:
				var nm := names[register_file_num - 1]
				if nm.strip_edges() == "":       # all-spaces -> "-" (:79-89)
					nm = "-"
					names[register_file_num - 1] = nm
				_register_file(register_file_num, nm)
			cue_change_state = CUE_CHANGE_STATE_1B
			cue_cover_start = CUE_COVER_START_1B
			cue_cover_stop = CUE_COVER_STOP_1B
			counter1 = 0
			state_pending = STATE_MAIN
			state = STATE_NULL


## FileSelect_register_file.gml (task #203 R6a): settings snapshot ->
## `_Save_File_Settings` + both quests' seeds into the slot, quest from
## START QUEST under rando / the ZELDA seam otherwise (:20-29), start
## handicaps (:52-137, rando-on only), then the generator ALWAYS runs for
## the start quest (:142-147 — a non-rando file still gets its vanilla
## overlay rows).
## When a file cannot be written the slot stays empty, and MAIN follows as after every DONE.
func _register_file(n: int, nm: String) -> void:
	var setts := rando.get_settings()
	var ron := rando.rando_on()
	# ensure both quests' seeds exist + hold the ^FFFFFFFF relation (:33-34)
	rando.change_seed(n, rando.file_seed(n, 1))
	var seeds_d := {1: rando.file_seed(n, 1), 2: rando.file_seed(n, 2)}
	var q := int(setts.get("_File_Start_Quest", 1)) if ron else quest_for_name(nm)
	if SaveGame.register_slot(n, nm, q, setts, seeds_d, true):
		RandoData.latch_generated(setts)
		OptionsMenu.save_prefs()
	else:
		_refused.append(n)
	_refresh_slots()                             # refresh_save_file_rando_info


## FileSelect_Eliminate_update.gml.
func _eliminate_update() -> void:
	var dir := _cursor_v_dir()
	if dir == 0 and GameInput.magic_pressed:
		dir = 1
	if dir != 0:
		eliminate_cursor = cursor_move_eliminate(eliminate_cursor, dir, _taken())
		name_pos = 0
		_sfx("_CursorFileSelect")
		return
	if GameInput.pause_pressed:
		if eliminate_cursor < SAVE_FILE_MAX:     # eliminate (:34-62)
			var fn := eliminate_cursor + 1       # _FILE_NUM (:26)
			if not SaveGame.eliminate_slot(fn):
				return                           # the file is still there, and so is its card
			_refresh_slots()
			# Eliminate_update:30-31: randomize() + a fresh random seed for
			# the freed slot (q2 = q1 ^ $FFFFFFFF) — a re-registered slot
			# must NOT reuse the stale seed (#217 audit F1).
			rando.change_seed(fn, FileSelectRando.new_seed())
			eliminate_cursor = cursor_move_eliminate(eliminate_cursor, 1, _taken())
			_sfx("_EliminateFile")
		else:                                    # DONE (:63-103)
			register_file_num = _free_slot()
			if register_file_num != 0:           # -> REGISTER
				register_cursor = register_file_num - 1
				rando.cursors[FileSelectRando.ST_MAIN] = 0
				cue_change_state = CUE_CHANGE_STATE_3A
				cue_cover_start = CUE_COVER_START_3A
				cue_cover_stop = CUE_COVER_STOP_3A
				state_previous = STATE_ELIMINATE
				state_pending = STATE_REGISTER
			else:                                # -> MAIN
				cue_change_state = CUE_CHANGE_STATE_1B
				cue_cover_start = CUE_COVER_START_1B
				cue_cover_stop = CUE_COVER_STOP_1B
				state_pending = STATE_MAIN
			counter1 = 0
			state = STATE_NULL


# ========================== NextLife hand-off ==============================

## FileSelect_Step.gml:95 -- the 16 settings whose file uses its rando seed
## for the run's engine RNG (`_USE_RANDO_SEED`). Not the same list as the
## 18-key `_RANDO_ON` census (rando_on): palette / tileset are absent here.
const USE_RANDO_SEED_KEYS := ["_Randomize_Item_Locations", "_Randomize_PBAG_Locations",
	"_Randomize_Skill_Locations", "_Randomize_Spell_Locations", "_Randomize_Spell_Cost",
	"_Randomize_Enemy_Method", "_Randomize_Enemy_Spawner", "_Randomize_Enemy_ENIGMA",
	"_Randomize_Enemy_HP", "_Randomize_Enemy_Damage", "_Randomize_Dungeon_Room",
	"_Randomize_Dungeon_Locations", "_Randomize_Dungeon_Boss", "_Randomize_Town_Locations",
	"_Randomize_Level_Cost", "_Randomize_XP"]


## FileSelect_Step.gml:94-101 `_USE_RANDO_SEED`: any of the 16 settings on
## (val() || ..., GML truth > 0.5). Its own flag -- a real file seed may be 0.
func file_start_uses_rando_seed() -> bool:
	for k in USE_RANDO_SEED_KEYS:
		if SaveGame.setting(k) > 0:
			return true
	return false


## FileSelect_Step.gml:102-106 `_SEED`: the selected file's seed under
## `_USE_RANDO_SEED`, else 0. FileSelect_get_file_seed(file, f.quest_num, 0) =
## dm_RandoSeeds[file, quest] with default 0 (rando.seeds, hydrated in open()).
func file_start_seed() -> int:
	if not file_start_uses_rando_seed():
		return 0
	return rando.file_seed(save_num_selected, SaveGame.quest_num)


## FileSelect_Step.gml:160-165, the last thing before room_goto_(5): the
## engine stream is re-seeded with the file-start seed (random_set_seed
## -> GmEngineRng.set_seed) and the NES LFSR is zeroed with
## RandomOG_started = 0 (GmRandom.reset: all 35 bytes 0, unseeded -- it
## re-seeds 165 the first frame the PC has state, update_og_rand:1-8).
func _file_start_rng() -> void:
	GmEngineRng.set_seed(file_start_seed())
	GmRandom.reset()


## GM room_goto_(rmB_NextLife) + g_Room_Start coming_from_FILE (:510-537):
## hp/mp refilled, xpPending zeroed, lives = STARTING_LIVES + the dolls
## (mod_START_RUN_LIVES=1).
## Every file start passes here -- new, continued, rando, quest 2 -- and only
## file starts do (the game-over CONTINUE never re-enters rmB_FileSelect).
func _begin_nextlife() -> void:
	SaveGame.file_start_puzzles(file_start_seed(),
		file_start_uses_rando_seed())            # FileSelect_Step.gml:107-159
	_file_start_rng()                            # FileSelect_Step.gml:160-165
	nl_active = true
	nl_counter1 = NL_COUNTER1_START
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX
	Player.lives = HardMode.run_lives(Balance.start("lives", STARTING_LIVES, 1, 99) + SaveGame.dolls)
	Player.xp_pending = 0
	RandoData.take_pc_palette()                  # p_Room_Start.gml:159-165
	var mn := _main_node()
	if mn != null and mn.has_method("stop_music"):
		mn.stop_music()                          # NextLife is silent


func _main_node() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	return tree.current_scene if tree != null else null


## NextLifeScreen_Step.gml: at counter1 == 121 -> update_change_room_1a
## (coming_from FILE -> f.reen = f.reen_new_run).
func _tick_nextlife() -> void:
	nl_counter1 = (nl_counter1 + 1) & 255
	if nl_counter1 == NL_ROOM_CHANGE_CUE:
		run_ready = true


# ============================== drawing ====================================

func _draw() -> void:
	if not build_visuals:
		return
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), C_BLK1)   # set_background_color(C_BLK1)
	if nl_active:
		_draw_nextlife(vs)
		return
	if covered:                                  # udp:174 cover clear
		return
	if state != STATE_NULL:
		_names_at = names_pos(state)
	_draw_names()                                # also between two pages, without the rest
	match state:
		STATE_MAIN:
			_draw_main()
		STATE_REGISTER:
			_draw_register()
		STATE_RANDO:
			_draw_rando()
		STATE_ELIMINATE:
			_draw_eliminate()


var _names_at := Vector2i(NAME_X1, NAME_Y1)     # saveNameX, saveNameY


## Step.gml:355-405
static func names_pos(st: int) -> Vector2i:
	match st:
		STATE_MAIN: return Vector2i(NAME_X1, NAME_Y1)
		STATE_RANDO: return Vector2i(NAME_X2, NAME_Y2 + RANDO_YOFF1)
	return Vector2i(NAME_X2, NAME_Y2)


## dl_can_color_file (udp:7-14): the files in use, or the one being registered.
func file_lit(i: int) -> bool:
	if state == STATE_MAIN or state == STATE_ELIMINATE or save_num_selected != 0:
		return registered[i]
	return i + 1 == register_file_num


func _draw_names() -> void:
	for i in SAVE_FILE_MAX:
		_text(_names_at.x, _names_at.y + SLOT_PAD * i, names[i],
			C_WHT1 if file_lit(i) else C_GRY1)


func _draw_dolls(x: int, y: int) -> void:
	for i in SAVE_FILE_MAX:
		_draw_doll(x, y + SLOT_PAD * i + 1, file_lit(i))


## FileSelect_Draw.gml case State_RANDO, with the names above and the fairy and dolls after.
func _draw_rando() -> void:
	rando.draw(self)
	var f := rando.fairy_pos()
	_draw_fairy(f.x, f.y)
	_draw_dolls(DOLL_X2, DOLL_Y2 + RANDO_YOFF1)


func _flash() -> int:                            # p.dg_PI_SEQ[#0,(g.counter1>>1)&3]
	return (counter1 >> 1) & 3


func _draw_main() -> void:
	# header + static furniture (build_surfaces.gml)
	var head := "S E L E C T"
	UIFont.draw(self, 240 - head.length() * 4, YT, head, C_WHT1)
	_draw_frame(XL, FRAME_YT, FRAME_CLMS, FRAME_ROWS)
	UIFont.draw(self, XL + 40, FRAME_YT + 16, "-NAME-     -LEVEL-", C_WHT1)
	UIFont.draw(self, XL + 32, FRAME_YT + 112, "REGISTER YOUR NAME", C_WHT1)
	UIFont.draw(self, XL + 32, FRAME_YT + 136, "ELIMINATION MODE", C_WHT1)
	for i in SAVE_FILE_MAX:
		var pi := C_WHT1 if cards[i].created else C_GRY1
		var ry := NAME_Y1 + SLOT_PAD * i
		# per-slot: stat icons + dashes (static) + live digits (Draw:71-80)
		for j in 3:
			var ic := _icon(["spr_Menu_Sword_icon_1a", "spr_menu_bottle_icon",
				"spr_Menu_Heart_icon_1a"][j])
			if ic != null:
				draw_texture(ic, Vector2(LEVELS_X + LEVELS_X_OFF * j, ry))
			UIFont.draw(self, LEVELS_X + LEVELS_X_OFF * j + 8, ry, "-", C_WHT1)
			if cards[i].created:
				_text(LEVELS_X + LEVELS_X_OFF * j + 16, ry,
					str([cards[i].atk, cards[i].mag, cards[i].lif][j]), pi)
		if cards[i].created:
			if int(cards[i].quest) == 2:         # quest-2 icon 668 (Draw:53-59)
				var qt := _icon("spr_2nd_quest_icon")
				if qt != null:
					draw_texture(qt, Vector2(QUEST_X, QUEST_Y + SLOT_PAD * i))
			_text(DEATHS_X, DEATHS_Y + SLOT_PAD * i + 1,
				"%03d" % int(cards[i].deaths), pi)   # 3-digit zero-pad (Draw:63-68)
	RandoUI.paint(self, rando_info(_flash()) + adventure_hint())
	# fairy (Step:354-365 + udp:26-32)
	var fy := FAIRY_Y1 + main_cursor * SLOT_PAD
	if main_cursor >= SAVE_FILE_MAX:
		fy += 8
		fy -= 4                                  # udp micro adj
	_draw_fairy(FAIRY_X1, fy)
	_draw_dolls(DOLL_X1, DOLL_Y1)


## With three files nobody gets to REGISTER, where one chooses an adventure: B does it here, and this says so.
func adventure_hint() -> Array:
	var words := AdventureSelect.BACK_KEYS + "CHOOSE AN ADVENTURE"
	return [RandoUI.text(240 - words.length() * 3, AdventureSelect.KEYS_Y, words, RandoUI.FONT2, RandoUI.DARK0)] if _say_b else []


## The panel of the file under the cursor (Draw:90-93), empty without one.
func rando_info(phase := 0) -> Array:
	if main_cursor >= SAVE_FILE_MAX or rando_infos[main_cursor].is_empty():
		return []
	return RandoInfo.layout(names[main_cursor], rando_infos[main_cursor],
		rando.file_seed(main_cursor + 1, 1), phase)


## The ADVENTURE row: what is played. While the cursor is on it, on the left, what Start does
func register_adventure_row() -> Array:
	var out := [RandoUI.text(NAME_X2, ADVENTURE_Y, "ADVENTURE", RandoUI.GAME, RandoUI.MENU1),
		RandoUI.text(NAME_X2 + 80, ADVENTURE_Y, AdventureSelect.cut(AdventureSelect.running_title(), ADVENTURE_LETTERS),
			RandoUI.GAME, RandoUI.MENU1)]
	if register_cursor == ROW_ADVENTURE:
		FileSelectRando.describe(out, ["ADVENTURE", "", "", _adventure_text])
	return out


## The RANDO row of the REGISTER page (Draw:98-117)
func register_rando_row() -> Array:
	var on := rando.is_on()
	var out := [RandoUI.text(NAME_X2, RANDO_TEXT_Y, "RANDO", RandoUI.GAME, RandoUI.MENU1),
		RandoUI.text(NAME_X2 + 48, RANDO_TEXT_Y, "ON" if on else "OFF", RandoUI.GAME,
			RandoUI.MENU1)]
	if on:
		out.append_array(RandoUI.seed_icons(NAME_X2 + 48 + 24, RANDO_TEXT_Y + 3,
			rando.file_seed(register_file_num, 1)))
	return out


## The DIFFICULTY row, and while the cursor is on it what it does, on the left as on the RANDO pages
func register_difficulty_row() -> Array:
	var out := [RandoUI.text(NAME_X2, DIFFICULTY_Y, "DIFFICULTY", RandoUI.GAME, RandoUI.MENU1),
		RandoUI.text(NAME_X2 + 88, DIFFICULTY_Y, "HARD" if int(rando.s[HardMode.SETTING]) == 1 else "NORMAL",
			RandoUI.GAME, RandoUI.MENU1)]
	if register_cursor == ROW_DIFFICULTY:
		FileSelectRando.describe(out, ["DIFFICULTY", "", "", DIFFICULTY_TEXT])
	return out


func _draw_register() -> void:
	_draw_header_strip(" REGISTER YOUR NAME ")
	RandoUI.paint(self, register_adventure_row() + register_rando_row() + register_difficulty_row())
	UIFont.draw(self, NAME_X2, DONE_Y_REGISTER, "DONE", C_WHT1)
	_draw_char_table(CHAR_WIN_YT)
	# fairy (Step:369-386 + udp:36-57)
	var fy := FAIRY_Y2 + register_cursor * SLOT_PAD
	if register_cursor >= SAVE_FILE_MAX:         # RANDO: FAIRY_Y2 + 3 * SLOT_PAD + 8 - 6
		fy = [ADVENTURE_Y, RANDO_TEXT_Y, DIFFICULTY_Y, DONE_Y_REGISTER][register_cursor - SAVE_FILE_MAX] + 5
	_draw_fairy(FAIRY_X2, fy)
	_draw_dolls(DOLL_X2, DOLL_Y2)
	# blink cursors (Draw:167-174): 8x8 C_ORG2 on timer & 8
	if register_cursor < SAVE_FILE_MAX and (timer & 8) != 0:
		draw_rect(Rect2(CURSOR_NAME_X1 + (name_pos << 3),
			CURSOR_NAME_Y1 + SLOT_PAD * register_cursor, CURSOR_SIZE, CURSOR_SIZE), C_ORG2)
		@warning_ignore("integer_division")
		var crow := char_cursor / CHAR_CLMS
		draw_rect(Rect2(CURSOR_CHAR_X1 + (char_cursor % CHAR_CLMS) * 16,
			CURSOR_CHAR_Y1 + crow * 16 + 16,
			CURSOR_SIZE, CURSOR_SIZE), C_ORG2)


## The letters and digits of a name (build_surfaces_1:129-183)
func _draw_char_table(y: int) -> void:
	_draw_frame(CHAR_WIN_XL, y, CHAR_WIN_CLMS, CHAR_ROWS * 2 + 3)
	for r in CHAR_ROWS:
		UIFont.draw(self, CHAR_TEXT_X, y + 16 + r * 16, CHAR_ROW_TEXT[r], C_WHT1)


func _draw_eliminate() -> void:
	_draw_header_strip(" ELIMINATION MODE ")
	UIFont.draw(self, NAME_X2, DONE_Y_ELIMINATE, "DONE", C_WHT1)
	_draw_char_table(CHAR_WIN_YT_ELIMINATE)      # GM shows it here too
	_draw_fairy(FAIRY_X2, FAIRY_Y2 + eliminate_cursor * SLOT_PAD)
	_draw_dolls(DOLL_X2, DOLL_Y2)


## PI_GUI1, or PI_GUI2 for a file that is not in use
func _text(x: float, y: float, text: String, col: Color) -> void:
	UIFont.draw_2slot(self, x, y, text, col, UIFont.GUI_SHADOW if col == C_WHT1 else C_BLK1)


func _draw_nextlife(vs: Vector2) -> void:
	# NextLifeScreen_Draw: black; name dot-padded + "* lives" at counter1>=5;
	# Link idle at >=6 (Create:16-40 positions, view-centre relative)
	var cx := vs.x * 0.5
	var cy := vs.y * 0.5
	if nl_counter1 >= NL_SHOW_INFO_CUE:
		var nm := SaveGame.save_name.strip_edges(false, true)
		nm += ".".repeat(maxi(0, NAME_LIMIT - nm.length()))
		UIFont.draw(self, cx - 88.0, cy - 24.0, nm, C_WHT1)
		UIFont.draw(self, cx + 24.0, cy - 24.0, "*", C_WHT1)
		UIFont.draw(self, cx + 32.0, cy - 24.0, str(Player.lives), C_WHT1)
	if nl_counter1 >= NL_SHOW_LINK_CUE:
		DeathScreen.draw_next_life_link(self, vs * 0.5)


# GM menu frame from TS_MENU (ts_Menu01) tiles $20/$21/$22.
func _draw_frame(x: int, y: int, clms: int, rows: int) -> void:
	var ts := Palette.recolored(Palette.MENU_TILES, Palette.GUI1)
	if ts == null:
		draw_rect(Rect2(x, y, clms * 8, rows * 8), C_WHT1, false, 1.0)
		return
	for i in rows:
		for j in clms:
			var idx := -1
			if i == 0 or i == rows - 1:
				idx = 0 if (j > 0 and j < clms - 1) else 2
			elif j == 0 or j == clms - 1:
				idx = 1
			if idx < 0:
				continue
			var t: int = FRAME_TSRC[idx]
			draw_texture_rect_region(ts, Rect2(x + (j << 3), y + (i << 3), 8, 8),
				Rect2((t & 15) << 3, (t >> 4) << 3, 8, 8))


## Header strip (build_surfaces_1:78-110): horizontal bars flanking the title.
func _draw_header_strip(text: String) -> void:
	var ts := Palette.recolored(Palette.MENU_TILES, Palette.GUI1)
	var w := text.length() * 8
	var half := (FRAME_CLMS * 8) >> 1              # DrawArea half width (112)
	var clms := (half - (w >> 1)) >> 3
	clms -= clms & 1
	if ts != null:
		var t: int = FRAME_TSRC[0]
		var src := Rect2((t & 15) << 3, (t >> 4) << 3, 8, 8)
		for i in clms:
			draw_texture_rect_region(ts, Rect2(240 - half + (i << 3), YT, 8, 8), src)
			draw_texture_rect_region(ts, Rect2(240 + half - (clms << 3) + (i << 3), YT, 8, 8), src)
	UIFont.draw(self, 240 - (w >> 1), YT, text, C_WHT1)


func _draw_fairy(x: int, y: int) -> void:
	var path := "res://assets/items/spr_Fairy%s_0.png" % ("A" if fairy_frame == 0 else "B")
	var tex := Palette.baked_mob_texture(path, "ORG")   # PI_MOB_ORG (Draw:148)
	if tex != null:
		# spr_FairyA/B are 8x16 origin (4,8) — GM draw_sprite_ anchors there,
		# aligning the fairy's top with the doll's top (fairy_y-8 = doll_y).
		draw_texture(tex, Vector2(x - 4, y - 8))


func _draw_doll(x: int, y: int, lit: bool) -> void:
	# Doll 667 under PI_PC1 when lit, PI_GUI2 grey otherwise (Draw:151-159).
	var key := "doll_lit" if lit else "doll_grey"
	if not _tex.has(key):
		var map := {}
		if lit:
			for k in Player.PC_PALETTE:
				map[k] = Color(Player.PC_PALETTE[k])
		else:                                    # PAL_GUI2 (p_init.gml:1203)
			map = {"#FFFFFF": C_GRY1, "#FF0000": Color("#3E3E3E"),
				"#0000FF": C_BLK1}
		_tex[key] = TitleScreen._bake_wrb("res://assets/ui/spr_Doll_PC_1a_WRB_0.png", map)
	if _tex[key] != null:
		draw_texture(_tex[key], Vector2(x, y))


func _icon(key: String) -> Texture2D:
	return PauseMenu._icon(key)


func _tex_load(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(path)
	return _tex[path]


# ============================= input helpers ===============================

## bit_dir(gui_tmr_cursor_v())
func _cursor_v_dir() -> int:
	var v := GameInput.cursor_v()
	return 0 if v == 0 else (1 if v & GameInput.D else -1)


func _sfx(theme: String) -> void:
	if Svc.audio != null:
		Svc.audio.play(theme)


## aud_play_sound of a sound that is not in the audio themes
func _sfx_file(fname: String) -> void:
	if Svc.audio != null:
		GameAudio.play_file(fname, 1.0, Svc.audio)
