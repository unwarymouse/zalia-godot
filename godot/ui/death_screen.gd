class_name DeathScreen
extends Control
## GM death presentation — the screen chain from PC death to Continue/Save,
## ported as ONE modal that mirrors PauseMenu's shape (open/tick()->bool/_draw).
## In GM this is four separate ROOMS reached by room_goto_ (RoomOrder in
## meta/general_info.json): rmB_Death(3) -> rmB_NextLife(5) | rmB_GameOver(6)
## -> rmB_ContinueSave(7). The port has no room stack, so the four screens are
## sub-phases here and the room_goto_ jumps become internal transitions; the
## final "re-enter the game" jump becomes main.death_refresh() (the existing
## fresh-scene rebuild), and "quit to title" becomes main.goto_title().
##
## Sources (extracted/code):
##   gml_Script_DeathScreen_Create/Step/Draw.gml
##   gml_Script_NextLifeScreen_Create/Step/Draw.gml
##   gml_Script_GameOverScreen_Create/Step/Draw.gml
##   gml_Script_ContinueSaveScreen_init/step/draw.gml
##   gml_Script_PC_update_death.gml   (the death TRIGGER -> room_goto_(3))
##   gml_Script_g_Room_Start.gml:362-391  (coming_from DEAD keeps lives /
##                                          coming_from CONT resets lives)
##
## Sim freeze: DEATH joins MenuDirector.GuiState, so MenuDirector.sim_frozen()
## is already true for the whole chain — the world does not tick under it.

# --- DeathScreen_Create.gml constants ---
const DEATH_FLASH_TIMER_START_CUE := 4    # counter at which the flash arms
const DEATH_FLASH_TIMER_DUR := 7          # flash "beats" (one per timer_b cycle)
const DEATH_FLASH_START_CUE := 5          # Draw shows nothing before this counter
const DEATH_SCREEN_END_DUR := 3           # black tail frames before the branch

# --- NextLifeScreen_Create.gml ---
const NL_COUNTER1_START := 2              # g.counter1 = 2 on entry
const NL_SHOW_INFO_CUE := 5               # counter1 >= this: save-name + *lives
const NL_SHOW_LINK_CUE := 6               # counter1 >= this: Link idle
const NL_ROOM_CHANGE_CUE := 121           # counter1 == this: re-enter the game

# --- GameOverScreen_Create.gml ---
const GO_TIMER := 242                     # frames on the GAME OVER screen
const GO_XP_PENALTY := 0.25               # mod_Gameover_XP_PENALTY (init_mod_control_props.gml:48)

# --- ContinueSaveScreen_init.gml ---
const CS_READY_CUE := 2                   # DELAY1 -> IDLE once counter reaches this
const CS_CONT_CUE := 8                    # NEXT_LIFE_SCREEN_CUE (CONTINUE dwell)
const CS_SAVE_CUE := 72                   # TITLE_SCREEN_CUE1 (SAVE dwell)
const CS_QUIT_CUE := 32                   # TITLE_SCREEN_CUE2 (QUIT dwell)

# --- lives model (g_Create.gml:1843; g_Room_Start.gml:382-391) ---
# Continue (coming_from CONT) resets lives to STARTING_LIVES + get_life_doll_count().
const STARTING_LIVES := 3

# --- colours (p_init.gml BGR ints -> RGB) ---
const C_BLK1 := Color("#010101")          # p_init:49 (65793)
const C_RED2 := Color("#FC7460")          # p_init:77 (6321404)
const C_RED3 := Color("#D82800")          # p_init:78 (10456); GameOver bg (p_init:675)
const C_WHT1 := Color("#FCFCFC")          # p_init:50 (16579836)
# dg_color_seq col 0 (p_init:657-660): C_VLT3 / C_RED3 / C_GRN2 / C_RED3, cycled
# by counter1 & 3 — the BackgroundFlash death strobe (same table main uses for
# the cast-flash, main.gd:98).
const FLASH_SEQ := [Color("#203CEC"), Color("#D82800"), Color("#4CDC48"), Color("#D82800")]

# atlas poses (Player.BEHAVIOR_COL): idle for NextLife, damage for the death silhouette
const LINK_COL_IDLE := 0
const LINK_COL_DAMAGE := 10

enum Phase { NONE, DEATH, NEXTLIFE, GAMEOVER, CONTINUE_SAVE }
enum CsState { DELAY1, IDLE, SELECTED }

var phase: int = Phase.NONE
var _player: Player = null

# DEATH sub-state
var _counter := 0
var _counter1 := 0                        # local g.counter1 (flash colour cycle)
var _flash_timer := 0                      # deathFlashTimer
var _end_timer := 0                        # deathScreenEndTimer

# NEXTLIFE sub-state
var _nl_counter1 := 0
var _from_continue := false                # true = coming_from CONT (reset lives)

# GAMEOVER sub-state
var _go_timer := 0

# CONTINUE_SAVE sub-state
const CS_LABELS := ["CONTINUE", "SAVE & QUIT", "QUIT ONLY"]
const OPT_CONT := 0
const OPT_SAVE := 1
const OPT_QUIT := 2
var _cs_state: int = CsState.DELAY1
var _cs_counter := 0
var _cs_timer := 0
var _cs_idx := OPT_CONT
var _cs_selected := false
var _cs_flash := 0                         # SaveFlash_count
## ContinueSaveScreen_init.gml:28-43: the first line gets blanks to its middle (11 - 3 of them)
const CS_CAUTION := ["        CAUTION", "TO AVOID DAMAGING GAME", "INFO  SAVED,  HOLD  IN",
	"RESET  BUTTON  AS  YOU", "TURN POWER OFF."]
const CS_CAUTION_SIZE := Vector2i(26, 13)  # Caution_W, Caution_H in tiles: 22 + 4, 5 + 4 + 4
const CS_PAD := 16                         # PAD1
const CS_SAVE_FLASHES := 8                 # SaveFlash_LIMIT
const CS_BGR1 := [C_RED2, C_RED3, C_BLK1]  # PI_BGR1 in this room (p_Room_Start.gml:294-297)

static var _pose_cache := {}               # skin, column, rows and colours -> the finished picture


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()


func is_open() -> bool:
	return phase != Phase.NONE


## Options FORCE GAMEOVER entry (update_QuitAppMenu.gml:148-156: death_count
## += lives, lives = 0 already applied by the caller; GM jumps straight to
## rmB_ContinueSave, skipping the GameOver screen).
func open_continue_save(player: Player) -> void:
	_player = player
	show()
	_enter_continue_save()
	queue_redraw()


## Enter at the DeathScreen phase (GM room_goto_(3) from PC_update_death). The
## caller (main, after stun expires on a dead PC) has already stopped the room
## music and played "_PC_Death".
func open(player: Player) -> void:
	_player = player
	phase = Phase.DEATH
	GameObj.g_room_start_draws()     # each death screen is its own GM room
	_counter = 0
	_counter1 = 0
	_flash_timer = 0
	_end_timer = 0
	show()
	queue_redraw()


## One step per frame. Returns true the frame the chain finishes (a re-entry or
## a quit has been requested) so MenuDirector can drop back to NONE.
func tick() -> bool:
	# update_game_timers.gml:1-4: the game's slow clock runs on through these rooms, and g steps
	# before the screen does
	var beat := GameObj.step_timer_b()
	var done := false
	match phase:
		Phase.DEATH:
			done = _tick_death(beat)
		Phase.NEXTLIFE:
			done = _tick_nextlife()
		Phase.GAMEOVER:
			done = _tick_gameover()
		Phase.CONTINUE_SAVE:
			done = _tick_continue_save()
		_:
			done = true
	queue_redraw()
	return done


# ============================ DEATH ========================================
## DeathScreen_Step.gml. The flash arms at counter 4 and lasts 7 beats, then a 3-frame black
## tail takes the life and branches. `beat` = g.timer_b == g.timer_b_DURATION1 (:18), one step
## in 21; the first one comes when the clock wraps, not 21 steps after the screen opens.
func _tick_death(beat: bool) -> bool:
	if _end_timer > 0:
		_end_timer -= 1
		if _end_timer == 0:
			# GM: f.death_count++; lives--; branch. Both stat mutations live on
			# the Player via the on_death() hook (leader adds it).
			Player.on_death()
			if Player.lives > 0:
				_enter_nextlife(false)        # room_goto_(5), coming_from DEAD
			else:
				_enter_gameover()             # room_goto_(6)
			return false                       # chain continues in the new phase
	if _flash_timer > 0 and beat:              # deathFlashTimer && timer_b==DURATION1
		_flash_timer -= 1
		if _flash_timer == 0:
			_end_timer = DEATH_SCREEN_END_DUR
	if _counter == DEATH_FLASH_TIMER_START_CUE:
		_flash_timer = DEATH_FLASH_TIMER_DUR
	_counter += 1
	_counter1 = (_counter1 + 1) & 255
	return false


func _draw_death() -> void:
	# DeathScreen_Draw.gml: nothing until counter 5 (the frozen room shows the
	# BackgroundColor_at_death frame); then the flash + black Link silhouette;
	# then the solid black tail.
	if _counter < DEATH_FLASH_START_CUE:
		return
	var vs := get_viewport_rect().size
	if _flash_timer > 0:
		# DeathScreen_Draw.gml:28-30: strobe ONLY when BackgroundFlash_setting
		# == 1; every other setting (default 2) shows solid C_RED3 — "matches
		# the gameover bgr color".
		var bg: Color = FLASH_SEQ[_counter1 & 3] if OptionsMenu.background_flash == 1 else C_RED3
		draw_rect(Rect2(Vector2.ZERO, vs), bg)
		_draw_dead_link()
		return
	if _end_timer > 0:
		draw_rect(Rect2(Vector2.ZERO, vs), C_BLK1)


## DeathScreen_Draw.gml:17-19: his centre where it was in the view, 9 px inside the screen.
static func death_spot() -> Vector2:
	const PAD := 9
	return Vector2(clampi(Player.last_dist.x, PAD, GmView.w - PAD),
		clampi(Player.last_dist.y, PAD, GmView.h - PAD))


## :20-31, black: the hurt cucco (sprite 617), the fairy, or Link in the hurt pose with the
## first shield and sword whatever he has; turned the way he looked.
static func death_picture() -> Texture2D:
	if Player.spells_active & 8:
		if Player.MOD_PC_CUCCO_1:
			return load("res://assets/cucco/spr_chicken_1a_damage_1a_0.png")
		return load("res://assets/items/spr_Fairy%s_0.png" % ("B" if GameObj.gcounter1 & 4 else "A"))
	return _link_pose(LINK_COL_DAMAGE, 0)


func _draw_dead_link() -> void:
	var tex := death_picture()                 # all three have their origin in the middle
	draw_set_transform(death_spot(), 0.0, Vector2(Player.last_x_scale, 1))
	draw_texture(tex, -tex.get_size() * 0.5, C_BLK1)
	draw_set_transform(Vector2.ZERO)


# ============================ NEXTLIFE =====================================
func _enter_nextlife(from_continue: bool) -> void:
	phase = Phase.NEXTLIFE
	GameObj.g_room_start_draws()
	if from_continue:
		Halloween.deal_town_music()            # Audio_Room_Start.gml:95
	_from_continue = from_continue
	_nl_counter1 = NL_COUNTER1_START           # g.counter1 = 2
	RandoData.take_pc_palette()                # p_Room_Start.gml:159-165
	# g_Room_Start.gml:362-372: hp and mp to the maximum and xpDrain 0, for CONT
	# and DEAD alike (FILE: file_select + main.file_run_start_resets)
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX
	Player.xp_drain = 0
	# coming_from CONT resets lives ON ROOM ENTRY (g_Room_Start.gml:382-391,
	# mod_START_RUN_LIVES=1: STARTING_LIVES + doll count) — so the NextLife
	# screen already SHOWS the fresh count (research Q7 display-order fix;
	# the reset used to sit in _reenter, after the screen).
	if from_continue:
		Player.lives = HardMode.run_lives(Balance.start("lives", STARTING_LIVES, 1, 99) + SaveGame.dolls)
		Player.recompute_xp_next_on_load()     # :392-415, after the xp penalty


## NextLifeScreen_Step.gml: counter1 (advanced by update_game_timers) runs up
## to ROOM_CHANGE_CUE (121), then update_change_room_1a() re-enters the game.
func _tick_nextlife() -> bool:
	_nl_counter1 = (_nl_counter1 + 1) & 255
	if _nl_counter1 == NL_ROOM_CHANGE_CUE:
		return _reenter(_from_continue)
	return false


func _draw_nextlife() -> void:
	# NextLifeScreen_Draw.gml: black bg; save-name + "* lives" at counter1>=5;
	# Link idle at counter1>=6. Name = the slot's save_name dot-padded to 8
	# (NextLifeScreen_Create.gml:21-22).
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), C_BLK1)
	var cx := vs.x * 0.5
	var cy := vs.y * 0.5
	if _nl_counter1 >= NL_SHOW_INFO_CUE:
		var name8 := SaveGame.save_name.strip_edges(false, true)
		if name8 == "":
			name8 = "LINK"
		name8 += ".".repeat(maxi(0, 8 - name8.length()))   # dot-pad to 8 (GM)
		UIFont.draw(self, cx - 88.0, cy - 24.0, name8)
		UIFont.draw(self, cx + 24.0, cy - 24.0, "*")
		UIFont.draw(self, cx + 32.0, cy - 24.0, str(Player.lives))
	if _nl_counter1 >= NL_SHOW_LINK_CUE:
		draw_next_life_link(self, vs * 0.5)


## NextLifeScreen_Create.gml:13-14, _Draw.gml:10: his centre is at (xc + 0 + 8, yc - 40 + 1 + 16),
## the 64 px picture 32 left of it and 32 above. `mid` = the middle of the view.
static func next_life_link_at(mid: Vector2) -> Vector2:
	return mid + Vector2(8 - 32, -23 - 32)


static func draw_next_life_link(on: CanvasItem, mid: Vector2) -> void:
	on.draw_texture(_link_pose(LINK_COL_IDLE, Player.items), next_life_link_at(mid))


# ============================ GAMEOVER =====================================
func _enter_gameover() -> void:
	phase = Phase.GAMEOVER
	GameObj.g_room_start_draws()
	_go_timer = GO_TIMER
	_sfx("_GannonLaugh")                       # GameOverScreen_Create.gml:12
	# f.xp = round(f.xp * 0.25), clamp 0..9999
	# (GML round = half to even: 10 xp -> 2.5 -> 2)
	Player.xp = clampi(FixedMath.gm_round(Player.xp * GO_XP_PENALTY), 0, 9999)


## GameOverScreen_Step.gml: timer-- ; at 0 -> ContinueSave (room_goto_(7)).
func _tick_gameover() -> bool:
	_go_timer -= 1
	if _go_timer <= 0:
		_enter_continue_save()
	return false


static var _ganon_tex: Texture2D = null

func _draw_gameover() -> void:
	# GameOverScreen_Draw.gml: red bg; Ganon sprite 720 spr_Game_Over_Screen
	# (256x224, pre-colored art) bottom-centred while timer>2 (:6-9); text
	# lines at y + 80 / + 24 more (Create:9-10) in PI_MOB_RED, which this room sets to
	# white letters with a black shadow (p_Room_Start.gml:290-293).
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), C_RED3)   # GameOverScreen_BGR_COLOR = C_RED3
	var cx := vs.x * 0.5
	var gx := cx - 128.0                          # viewXC - w/2
	var gy := vs.y - 224.0                        # viewYB - h (bottom aligned)
	if _go_timer > 2:                             # hidden for the final 2 frames
		if _ganon_tex == null:
			_ganon_tex = load("res://assets/ui/spr_Game_Over_Screen_0.png")
		if _ganon_tex != null:
			draw_texture(_ganon_tex, Vector2(gx, gy))
	var l1 := "GAME  OVER"
	var l2 := "RETURN OF GANON"
	UIFont.draw_2slot(self, cx - l1.length() * 4.0, gy + (0xA << 3), l1, C_WHT1, C_BLK1)
	UIFont.draw_2slot(self, cx - l2.length() * 4.0, gy + (0xA << 3) + (0x3 << 3), l2, C_WHT1, C_BLK1)


# ========================== CONTINUE_SAVE ==================================
func _enter_continue_save() -> void:
	phase = Phase.CONTINUE_SAVE
	GameObj.g_room_start_draws()
	Halloween.deal_town_music()                # coming_from CONT (g_Room_Start:57-59)
	_cs_state = CsState.DELAY1
	_cs_counter = 0
	_cs_timer = 0
	_cs_idx = OPT_CONT
	_cs_selected = false
	_cs_flash = 0
	# rmB_ContinueSave forces the "_ContinueSave" theme (Audio_Room_Start.gml:
	# 28-31; the file landed with the W2 audio wave)
	var mn := _main()
	if mn != null and mn.has_method("_play_music"):
		mn._play_music("_ContinueSave")


## ContinueSaveScreen_step.gml — DELAY1 -> IDLE (cursor + confirm) -> SELECTED
## (per-option dwell). counter is repurposed as the per-option dwell clock:
## on confirm GM sets counter = Options_idx, then counts up to the option's cue.
func _tick_continue_save() -> bool:
	if _cs_timer > 0:
		_cs_timer -= 1
	match _cs_state:
		CsState.DELAY1:
			if _cs_timer == 0 and _cs_counter >= CS_READY_CUE:
				_cs_state = CsState.IDLE
		CsState.IDLE:
			if _cs_timer == 0:
				var dir := _cursor_v_dir()
				if dir == 0 and GameInput.magic_pressed:
					dir = 1
				if dir != 0:
					_cs_idx = (_cs_idx + dir + CS_LABELS.size()) % CS_LABELS.size()
					_sfx("_CursorSpellMenu")
				elif GameInput.pause_pressed:
					# file_save(f.file_num, 0). Not written: the screen stays, the run is not over
					if _cs_idx == OPT_SAVE and not _save_game():
						return false
					_cs_counter = _cs_idx          # GM counter = Options_idx quirk
					_sfx("_ItemDrop")
					_cs_selected = true
					_cs_state = CsState.SELECTED
		CsState.SELECTED:
			if _cs_timer == 0:
				match _cs_idx:
					OPT_CONT:
						if _cs_counter >= CS_CONT_CUE:
							# audio_group_stop_all(mus) + room_goto_(5)
							# (ContinueSaveScreen_step.gml:42-52): back through
							# NextLife, coming_from CONT
							var mn := _main()
							if mn != null and mn.has_method("stop_music"):
								mn.stop_music()
							_enter_nextlife(true)
							return false
					OPT_SAVE:
						if _cs_counter >= CS_SAVE_CUE:
							return _quit_to_title()
						if (_cs_counter & 7) == 4:
							_cs_flash += 1             # :78-81
					OPT_QUIT:
						if _cs_counter >= CS_QUIT_CUE:
							return _quit_to_title()
	_cs_counter += 1
	return false


## ContinueSaveScreen_init.gml:71-89 around the middle of the view: the corner of the options,
## of the caution box and the middle of the cursor. The whole is 13 + 3 * 2 + 2 rows high.
static func cs_layout(mid: Vector2i) -> Dictionary:
	var rows := CS_CAUTION_SIZE.y + CS_LABELS.size() * 2 + 2
	var opts := Vector2i(mid.x - 40, mid.y - (rows << 2))
	return {"options": opts,
		"caution": Vector2i(mid.x - (CS_CAUTION_SIZE.x << 2), opts.y + CS_LABELS.size() * 16 + 16),
		"cursor": opts + Vector2i(-8 + 4 - 1, 4)}


## ContinueSaveScreen_draw.gml:58-66: SAVE & QUIT blinks red while the file is written.
func _cs_save_is_red() -> bool:
	return _cs_selected and _cs_idx == OPT_SAVE and _cs_flash <= CS_SAVE_FLASHES \
		and (_cs_counter & 4) != 0


func _draw_continue_save() -> void:
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), C_BLK1)
	if _cs_state == CsState.DELAY1:
		return
	var at := cs_layout(Vector2i(vs * 0.5))
	# the caution box, framed with the menu tiles, all of it in PI_BGR1 (:14-57)
	var box: Vector2i = at.caution
	var ts := Palette.recolored(Palette.MENU_TILES, CS_BGR1)
	for i in CS_CAUTION_SIZE.y:
		for j in CS_CAUTION_SIZE.x:
			var side := j == 0 or j == CS_CAUTION_SIZE.x - 1
			var edge := i == 0 or i == CS_CAUTION_SIZE.y - 1
			if side or edge:
				var tsrc := 34 if side and edge else (33 if side else 32)
				draw_texture_rect_region(ts, Rect2(box + Vector2i(j, i) * 8, Vector2(8, 8)),
					Rect2((tsrc & 15) << 3, (tsrc >> 4) << 3, 8, 8))
	for i in CS_CAUTION.size():
		UIFont.draw_2slot(self, box.x + CS_PAD, box.y + CS_PAD + CS_PAD * i, CS_CAUTION[i],
			CS_BGR1[0], CS_BGR1[2])
	for i in CS_LABELS.size():
		var pal: Array = CS_BGR1 if i == OPT_SAVE and _cs_save_is_red() else Palette.GUI1
		UIFont.draw_2slot(self, at.options.x, at.options.y + CS_PAD * i, CS_LABELS[i], pal[0], pal[2])
	# Cursor_SPRITE 670, 8x8 with its origin in the middle
	draw_texture(Palette.recolored("res://assets/ui/spr_menu_bottle_icon_0.png", Palette.GUI1),
		at.cursor + Vector2i(-4, -4 + CS_PAD * _cs_idx))


# ============================ helpers ======================================
## The frame's re-entry into the game (GM NextLife -> update_change_room_1a).
## coming_from DEAD (:31-34): the death room's recorded entry reen — the
## port's main.death_refresh() (fresh rebuild of the SAME room at its entry
## cell) matches. coming_from CONT (:27-29): get_continue_reen() — GM does
## NOT rebuild the death room; it re-enters at the palace entrance / the
## last-save town (main.continue_run(), MenuDirector.continue_exit).
## Lives were already reset on NextLife ENTRY (g_Room_Start:532-537).
func _reenter(from_continue: bool) -> bool:
	var mn := _main()
	if from_continue and mn != null and mn.has_method("continue_run"):
		mn.continue_run()
	elif mn != null and mn.has_method("death_refresh"):
		mn.death_refresh()
	_close()
	return true


## GM SAVE & QUIT / QUIT ONLY -> goto_title_rm() (ContinueSaveScreen_step +
## goto_title_rm.gml). Fallback (no main, probes): re-enter.
func _quit_to_title() -> bool:
	var mn := _main()
	if mn != null and mn.has_method("goto_title"):
		mn.goto_title()
		_close()
		return true
	return _reenter(true)


## SAVE & QUIT: file_save(f.file_num, 0) + set_saved_value(_XP). The port's
## SaveGame.save writes the xp as well, so one call. False: not written.
func _save_game() -> bool:
	var mn := _main()
	var scene := ""
	if mn != null:
		if "scenes" in mn and "idx" in mn and not mn.scenes.is_empty():
			scene = str(mn.scenes[mn.idx])
		elif "current_room" in mn:
			scene = str(mn.current_room)
	return SaveGame.save(scene)


func _close() -> void:
	phase = Phase.NONE
	_player = null
	hide()


func _main() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	return tree.current_scene if tree != null else null


func _sfx(theme: String) -> void:
	if Svc.audio != null:
		Svc.audio.play(theme)


## bit_dir(gui_tmr_cursor_v())
func _cursor_v_dir() -> int:
	var v := GameInput.cursor_v()
	return 0 if v == 0 else (1 if v & GameInput.D else -1)


func _draw() -> void:
	match phase:
		Phase.DEATH:
			_draw_death()
		Phase.NEXTLIFE:
			_draw_nextlife()
		Phase.GAMEOVER:
			_draw_gameover()
		Phase.CONTINUE_SAVE:
			_draw_continue_save()


## draw_pc_skin.gml: column `col` of the chosen skin with the shield and sword of `items`, in
## Link's colours (PI_PC1 of the room), 64x64.
static func _link_pose(col: int, items: int) -> Texture2D:
	var rows := PCSkins.rows_for(items)
	var key := [PCSkins.current, col, rows, Player.palette_colors(0, false)]
	if not _pose_cache.has(key):
		var sheet := PCSkins.texture().get_image()
		sheet.convert(Image.FORMAT_RGBA8)
		var frame := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for row in rows:
			frame.blend_rect(sheet, Rect2i(col * 64, row * 64, 64, 64), Vector2i.ZERO)
		_pose_cache[key] = PauseMenu._pc_baked(frame)
	return _pose_cache[key]
