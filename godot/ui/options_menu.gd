class_name OptionsMenu
extends Control
## GM OptionsMenu — OPTIONS PARITY Phase A (notes/OPTIONS_PARITY_PLAN.md).
##
## Sources (ZALiA-src/scripts): update_OptionsMenu.gml (action-room gate :1-4,
## 'O' = key 79, open/close sub-states + row-reveal anim :30-145),
## udp_OptionsMenu.gml (window geometry), OptionsMenu_Create.gml (row registry
## :86-162, descriptions, layout :583-663, sounds :41-43),
## OptionsMenu_Draw.gml (0.9-alpha black sheet :25-28, TSRC frame ring :31-66,
## info divider, page header :71-100), OptionsMenu_Draw_Main.gml (row spacing
## :18-44, volume bars :62-89, right-aligned fullscreen/scale :177-226, footer
## descriptions + arrows :258-296), OptionsMenu_Main_update.gml (row actions),
## update_game_window_1a.gml (fullscreen 'F' / CTRL+G scale chords :43-98),
## save_game_pref.gml / load_game_pref.gml (UserPreferences.txt keys).
##
## OptionsMenu_RandoOptions_update.gml / _Draw_RandoOptions.gml: the RANDO OPTIONS page; its
## states live in RandoData.
## Not here: the DEV TOOLS rows drawn dim (DEFERRED.md);
## prefs live in user://preferences.json under the UserPreferences.txt key names.

const PREFS_PATH := "user://preferences.json"
## The live prefs file. Defaults to PREFS_PATH (the game is unchanged);
## probes point it at user://probe_slots/ so a run never rewrites the
## player's real preferences.json.
static var prefs_path := PREFS_PATH

# --- defaults, all GML-cited ---
# snd/mus 0-10, default 5 (Audio_Create.gml:281-286 Volume_DEFAULT)
static var snd_vol := 5
static var mus_vol := 5
static var fullscreen := false                # window_get_fullscreen default
static var window_scale := 4                  # g_Create.gml:162, less if the
											  # screen is too small (_set_scale)
static var background_flash := 2              # p.BackgroundFlash_setting = $2
											  # (p_init.gml:1042)
static var dlg_speed := 2                     # g.mod_DLG_SPEED = 2
											  # (init_mod_control_props.gml:92)
const DLG_SPEED_MAX := 5                      # init_mod_control_props.gml:31
static var torch_lighting := 1                # g.torch_lighting_method = 1 AUTO
											  # (g_Create.gml:463-464)
static var hud_state := 2                     # global.HUD_state = 2 (g_Create:470-472)
static var quest_timer_show := 0              # global.QuestTimer_show = false
static var black_bgr := false                 # g.all_bg_black_only (update_Pallete_1a:66-69)
											  # (g_Create.gml:373) — STUB
# screen shake lives on BossDirector.screen_shake_enabled
# (ScreenShake_user_pref = true, g_Create.gml:835)

# GM cast-flash color choices (p_init.gml:1036-1041): setting 0 = no flash,
# 1 = the dg_color_seq strobe, 2..4 = solid list color.
const FLASH_COLORS := [Color("#010101"), Color("#010101"), Color("#D82800"),
	Color("#203CEC"), Color("#4CDC48")]   # C_BLK1/(strobe)/C_RED3/C_VLT3/C_GRN2
const FLASH_LABELS := ["NONE", "FLASHING", "RED", "VIOLET", "GREEN"]

const C_WHT1 := Color("#FCFCFC")
const C_GRY1 := Color("#BCBCBC")
const C_WHT2 := Color("#F1F2F1")
const C_GRY2 := Color("#A7A9A7")
const C_GRY4 := Color("#3E3E3E")

## OptionsMenu_Create.gml:44-48 as W R B: the text of the cursor's row, of the others,
## and PI_DARK2 (PI_GUI2 in the order R W B).
const PI_MENU1 := Palette.GUI1
const PI_MENU2 := [Color("#BCBCBC"), Color("#A40000"), Color("#24188C")]
const PI_DARK2 := [Color("#3E3E3E"), Color("#BCBCBC"), Color("#010101")]

const DURATION0 := 4                          # OptionsMenu_Create.gml:7-9
const DURATION1 := 8
const DURATION2 := 2

# --- GM window geometry (OptionsMenu_Create.gml:632-663 + udp_OptionsMenu) ---
const MAIN_CLMS := 36       # Main_CLMS = max(CLMS+10=36, maxlabel/8+10=26);
							# CLMS = GUI_WIN_CLMS2(24, g_Create:1117) + 2
const MAIN_ROWS := 33       # Main_ROWS = (viewH 270 >> 3)
const CONTROLS_CLMS := 29   # InputConfig_CLMS = CLMS + 3 (:641)
const CONTROLS_ROWS := 26   # InputConfig_ROWS = (10 << 1) + 6 (:644)
const ANIM_FRAMES := 11     # ANIM_FRAMES_DEF = PauseMenu Window_ROWS_DEF 23 >> 1 (:663)

enum Page { MAIN, OTHER, CONTROLS, AUDIO_CUSTOM, DEV_TOOLS, RANDO }
enum Sub { CLOSED, OPENING1, OPENING_ANIM, OPEN, CLOSING1, CLOSING_ANIM, CLOSING3 }

var page: int = Page.MAIN
var cursor := 0                # the open page's row
var main_cursor := 0           # MainOption while another page is open
var _open := false
var sub: int = Sub.CLOSED
var anim_frame := 0
var timer := 0
var timer2 := 0
var _editing := false          # InputConfigState_EDITING (Phase B)
var _joy_prev := {}            # per-button edge detection while editing
var _frames := 0               # PCSpriteWalk cadence (update_OptionsMenu:7-15)

# udp_OptionsMenu.gml, for this frame; x as seen on the screen
var win_x := 144               # drawX
var win_clms := MAIN_CLMS      # draw_clms_count
var win_rows_max := MAIN_ROWS  # draw_rows_max
var win_rows := 0              # draw_rows_count
var text_xl: int:              # TextArea1_xl
	get: return win_x + 20
var text_xr: int:              # TextArea2_xr
	get: return win_x + (win_clms << 3) - 12
var info_xr: int:
	get: return win_x + (win_clms << 3) - 16
var info_yt: int:
	get: return ((win_rows_max - 6) << 3) + 9

# --- CUSTOMIZE RANDOM AUDIO page (OptionsMenu_AudioCustom_*, Phase D) --------
# fixed rows 0-2 then one row per MUSIC theme (Create:283-326)
const AC_BACK := 0
const AC_TOGGLE_ALL := 1
const AC_TOGGLE_SET := 2
const AC_THEMES := 3
var ac_cursor := 0
var ac_cursor2 := 0            # sub-row inside the open sub-menu
var ac_open := -1              # row whose sub-menu is open (-1 = none)
var _ac_preview := false       # a preview track owns the music player

## EDIT CONTROLS rows (OptionsMenu_Create.gml:165-214 order). The first one and AUTODETECT are the port's own (user,
## 2026-12-25). GP_SLOTS: what a row binds, "" = nothing.
const GP_SLOTS := ["", "right", "left", "down", "up", "magic", "pause", "attack", "jump", "", "", ""]
const GP_LABELS := ["CONTROLLER SLOT", "RIGHT", "LEFT", "DOWN", "UP", "MAGIC", "PAUSE", "ATTACK", "JUMP",
	"AUTODETECT", "SET DEFAULTS", "BACK"]
const SLOTS := 4                               # as many as the row offers
var _pads_prev := []                           # the pads with a button held, while AUTODETECT waits


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()


func is_open() -> bool:
	return _open


## OpenClose_Key_pressed (:28): the O key, or the pad's Y with both shoulders held.
static func open_key_pressed() -> bool:
	return GameInput.key_pressed(KEY_O) or (GameInput.other_held(3) and GameInput.other_held(4) and GameInput.other2_pressed)


func open() -> void:
	_open = true
	page = Page.MAIN
	cursor = 0
	_editing = false
	timer = 0
	sub = Sub.OPENING1
	anim_frame = 0
	win_rows = 0
	show()
	queue_redraw()


## One update_OptionsMenu.gml. True on the frame the menu is closed.
func tick() -> bool:
	if not _open:
		return true
	_frames += 1
	GameInput.every_pad = sub == Sub.OPEN and page == Page.CONTROLS
	if timer2 > 0:
		timer2 -= 1
	match sub:
		Sub.OPENING1:
			_sfx("_OpenGUI")
			timer = 2
			sub = Sub.OPENING_ANIM
		Sub.OPENING_ANIM:
			_udp()
			if timer > 0:
				timer -= 1
			else:
				anim_frame += 1
				if anim_frame == ANIM_FRAMES:
					sub = Sub.OPEN
		Sub.OPEN:
			_udp()
			if timer > 0:
				timer -= 1
				if _editing:
					_joy_pressed_edge()          # a press under the timer is lost
					_pads_pressed_edge()
			elif open_key_pressed():
				sub = Sub.CLOSING1
			else:
				match page:
					Page.MAIN: _tick_main()
					Page.AUDIO_CUSTOM: _tick_audio_custom()
					Page.CONTROLS: _tick_controls()
					Page.RANDO: _tick_rando()
					_: _tick_list()
		Sub.CLOSING1:
			_udp()
			_sfx("_OpenGUI")
			timer = 0
			sub = Sub.CLOSING_ANIM
		Sub.CLOSING_ANIM:
			if anim_frame != 0:
				_udp()
			else:
				sub = Sub.CLOSING3
			anim_frame -= 1
		Sub.CLOSING3:
			_shut()
	queue_redraw()
	return not _open


func _shut() -> void:
	sub = Sub.CLOSED
	win_rows = 0
	timer = 0
	_open = false
	GameInput.every_pad = false
	hide()


## udp_OptionsMenu.gml:1-32
func _udp() -> void:
	win_clms = CONTROLS_CLMS if page == Page.CONTROLS else MAIN_CLMS
	win_rows_max = CONTROLS_ROWS if page == Page.CONTROLS else MAIN_ROWS
	win_rows = win_rows_max if anim_frame == ANIM_FRAMES else anim_frame << 1
	var x := 112
	var mn := _main_node()
	if mn != null and "player" in mn and mn.player != null:
		x = EnemyAmbush.view_xl_og(mn.player.xl + 8)
	x = GameObj.gm_clamp(((x + 40) >> 4) << 4, ((GmView.xl >> 3) << 3) + 32,
		(((GmView.xl + GmView.w) >> 3) << 3) - 32 - (win_clms << 3))
	win_x = x - GmView.xl


## Backout_requested (:29)
static func _backout() -> bool:
	return GameInput.other1_pressed or GameInput.key_pressed(KEY_ESCAPE) \
		or GameInput.key_pressed(KEY_BACKSPACE)


## a_button_pressed / start_button_pressed; the MAIN and the controls page take Space and
## Enter as well.
static func _confirm(keys := false) -> bool:
	return GameInput.jump_pressed or GameInput.pause_pressed or (keys
		and (GameInput.key_pressed(KEY_SPACE) or GameInput.key_pressed(KEY_ENTER)))


func _open_page(p: int) -> void:
	main_cursor = cursor
	page = p
	cursor = 0
	_sfx("_ChooseChar")
	timer = DURATION1


func _to_main(t: int) -> void:
	page = Page.MAIN
	cursor = main_cursor
	_sfx("_Stab")
	timer = t


func _step_cursor(rows: Array, dir: int) -> void:
	for i in rows.size():
		cursor = posmod(cursor + dir, rows.size())
		if rows[cursor].get("avail", true):
			break
	_sfx("_CursorSpellMenu")
	timer2 = DURATION2


## OptionsMenu_Main_update.gml. FULLSCREEN and APP SCALE are window_step's.
func _tick_main() -> void:
	var rows := _rows()
	var id := str(rows[cursor].id)
	if _backout() or (id == "close" and _confirm(true)):
		_sfx("_Stab")
		timer = DURATION1
		sub = Sub.CLOSING1
		return
	if _confirm(true):
		match id:
			"audio_set":
				if AudioSets.current == "_RandomCustom":
					_open_page(Page.AUDIO_CUSTOM)
					ac_cursor = 0
					ac_cursor2 = 0
					ac_open = -1
					_ac_preview = false
					var amn := _main_node()
					if amn != null and "music_player" in amn and amn.music_player != null:
						amn.music_player.stop()   # audio_group_stop_all(1)
					return
			"controls":
				_editing = false
				_open_page(Page.CONTROLS)
				return
			"devtools":
				_open_page(Page.DEV_TOOLS)
				return
			"other":
				_open_page(Page.OTHER)
				return
			"rando":
				_open_page(Page.RANDO)
				return
			"gameover":                                # QuitAppMenu_trigger_open
				_sfx("_OpenGUI")
				_shut()
				var mn := _main_node()
				if mn != null and "_quit_menu" in mn and mn._quit_menu != null:
					mn._quit_menu.force_trigger_open()
				return
	var v := GameInput.cursor_v()
	var h := GameInput.cursor_h()
	if timer2 == 0 and v != 0:
		_step_cursor(rows, 1 if v & GameInput.D else -1)
	elif h != 0:
		_adjust(rows[cursor], 1 if h & GameInput.R else -1)


## OptionsMenu_Other_update.gml / OptionsMenu_DevTools_update.gml
func _tick_list() -> void:
	var rows := _rows()
	var id := str(rows[cursor].id)
	if _backout() or (id == "back" and _confirm()):
		_to_main(DURATION0 if page == Page.OTHER else DURATION1)
		return
	if timer2 == 0 and (GameInput.magic_pressed
			or GameInput.pressed & (GameInput.D | GameInput.U)):
		_step_cursor(rows, 1 if GameInput.magic_pressed or GameInput.pressed & GameInput.D else -1)
		return
	if id == "gee":
		if _confirm():
			_sfx("_ChooseChar")
			_shut()
			MenuDirector.open_gee()
	elif id == "dt_default":
		if _confirm():                                 # DevTools_update case 1
			DevFlags.set_all_default()
			black_bgr = false
			save_prefs()
			apply_prefs(_main_node())
			_sfx("_ChooseChar")
			_sfx("_BlockBreak")
			timer = DURATION1
	elif _confirm() or GameInput.pressed & (GameInput.R | GameInput.L):
		_adjust(rows[cursor], -1 if GameInput.pressed & GameInput.L else 1)


## OptionsMenu_RandoOptions_update.gml. The cursor passes over the rows that are not
## available, but it starts on the first one either way, and that one can be changed then.
func _tick_rando() -> void:
	var rows := _rows()
	var id := str(rows[cursor].id)
	if _backout() or (id == "back" and _confirm()):
		_to_main(DURATION1)
		return
	if timer2 == 0 and (GameInput.magic_pressed
			or GameInput.pressed & (GameInput.D | GameInput.U)):
		var dir := 1 if GameInput.magic_pressed or GameInput.pressed & GameInput.D else -1
		for i in rows.size():
			cursor = posmod(cursor + dir, rows.size())
			if rows[cursor].avail:
				_sfx("_CursorSpellMenu")
				break
		timer2 = DURATION2
		return
	if id == "back" or not (_confirm() or GameInput.pressed & (GameInput.R | GameInput.L)):
		return
	var step := 1 if _confirm() or GameInput.pressed & GameInput.R else -1
	match id:
		"marks", "palette":                      # MarkItemLocations / RandoPalette_STATE_COUNT
			RandoData.set_state(id, posmod(RandoData.state(id) + step, 3))
		"requirement":                           # :177-200, into the file itself
			SaveGame.set_file_setting("_Crystal_Required_Count", posmod(
				SaveGame.setting("_Crystal_Required_Count", REQUIREMENT_MAX) + step,
				REQUIREMENT_MAX + 1))
		_:
			RandoData.set_state(id, 0 if RandoData.state(id) else 1)
	if id != "requirement":
		save_prefs()
	_sfx("_ChooseChar")
	timer = DURATION1


const REQUIREMENT_MAX := 6           # global.RandoDungeonRequirement_MAX (_MIN is 0)

# ============================ row registries ================================

## The RANDO OPTIONS page (OptionsMenu_Create.gml:612-762, OptionsMenu_option_is_avail.gml).
## A value that is off is drawn in PI_DARK1, whose text colour is the one of PI_MENU2.
func _rando_rows() -> Array:
	var items := SaveGame.setting("_Randomize_Item_Locations") != 0
	var keys := SaveGame.setting("_Randomize_Key_Locations") != 0
	var enemies := SaveGame.setting("_Randomize_Enemy_Method") != 0 \
		or SaveGame.setting("_Randomize_Enemy_Spawner") != 0 \
		or SaveGame.setting("_Randomize_Enemy_ENIGMA") != 0
	var rows: Array = [
		{"id": "marks", "label": "MARK ITEM LOCATIONS",
			"avail": items or keys or SaveGame.setting("_Randomize_PBAG_Locations") != 0,
			"desc": ["0: OFF", "1: MARK ACQUIRED ITEM LOCATIONS",
				"2: MARK ITEM LOCATIONS AND ACQUIRED INFO"]},
		{"id": "hints", "label": "ITEM LOCATION HINTS", "avail": items,
			"desc": ["NPCS WITH A '?' OVER THEIR HEAD GIVE A HINT TO THE LOCATION OF AN ITEM",
				"HIGHLY RECOMMENDED FOR ITEM RANDO"]},
		{"id": "map_keys", "label": "KEYSANITY - MAP ITEMS SHOW KEYS", "avail": keys,
			"desc": ["MAP ITEMS WILL SHOW LOCATIONS OF KEYS ON THE OVERWORLD",
				"THIS OPTION IS ONLY AVAILABLE FOR KEYSANITY"]},
		{"id": "enemies", "label": "ENEMY RANDO", "avail": enemies,
			"desc": ["THIS IS JUST HERE SO YOU CAN TURN ENEMY RANDO OFF IN CASE OF ANY ISSUES WITH IT"]},
		{"id": "tilesets", "label": "DUNGEON GRAPHICS RANDO",
			"desc": ["ON: DUNGEONS USE GRAPHICS RANDOMLY PICKED FOR THIS QUEST",
				"COSMETIC ONLY - DOES NOT AFFECT GAMEPLAY"]},
		{"id": "ow_tsrc", "label": "OVERWORLD BIOME RANDO",
			"avail": not RandoData.ow_tsrc_map().is_empty(),
			"desc": ["OVERWORLD BIOMES ARE SHUFFLED",
				"THIS DEACTIVATES SLOW SWAMP WALK SPEED IN THE OVERWORLD"]},
		{"id": "scenes", "label": "ROOM RANDO",
			"desc": ["ROOMS WITH EQUAL TRAVERSAL REQUIREMENTS ARE SHUFFLED"]},
		{"id": "palette", "label": "PALETTE RANDO",
			"desc": ["1: ONLY PLAYER AND DUNGEONS USE THEIR RANDOMIZED COLORS",
				"2: ALL SCENES USE THEIR RANDOMIZED COLORS"]},
		{"id": "requirement", "label": "DUNGEONS REQUIREMENT",
			"value": str(SaveGame.setting("_Crystal_Required_Count", REQUIREMENT_MAX)),
			"desc": ["HOW MANY DUNGEONS MUST BE COMPLETED TO GET INTO THE FINAL DUNGEON"]},
		{"id": "back", "label": "BACK", "space": 12,
			"desc": ["RETURN TO THE MAIN OPTIONS MENU"]},
	]
	for r in rows:
		r.merge({"font": 2, "space": 6, "avail": true})
		if RandoData.STATE_DEFAULTS.has(r.id):
			var v := RandoData.state(r.id)
			r["value"] = str(v) if r.id in ["marks", "palette"] else ("ON" if v else "OFF")
	return rows



## MAIN page (OptionsMenu_Create.gml:86-162): GM order, labels, descriptions
## verbatim. `space` = extra px above the row (Draw_Main:18-44); `font` 1 = the
## 8x8 game font, 2 = the 6x6 menu font; `arrows` = the ◄ ► description prefix
## (Draw_Main:277-290).
func _rows() -> Array:
	if page == Page.RANDO:
		return _rando_rows()
	if page == Page.MAIN:
		return [
			{"id": "snd", "label": "SOUND ", "font": 1, "space": 0,
				"desc": ["SOUND-FX VOLUME"]},
			{"id": "mus", "label": "MUSIC ", "font": 1, "space": 1,
				"desc": ["MUSIC VOLUME"]},
			{"id": "audio_set", "label": "AUDIO SET", "font": 2, "space": 4,
				"arrows": true,
				"desc": [": CYCLE THROUGH SETS",
					"PRESS START ON RANDOM-CUSTOM TO PICK AND CHOOSE WHICH TRACKS WILL BE IN THE RANDOM POOL"]},
			{"id": "skin", "label": "PLAYER SKIN", "font": 2, "space": 8,
				"arrows": true,
				"desc": [": CYCLE THROUGH PLAYER SKINS",
					"THESE ARE ONLY COSMETIC AND DO NOT AFFECT GAMEPLAY"]},
			{"id": "controls", "label": "EDIT CONTROLS", "font": 2, "space": 2,
				"desc": ["INPUT CONFIGURATION FOR CONTROLLERS"]},
			{"id": "fullscreen", "label": "FULLSCREEN STATE", "font": 2, "space": 4,
				"desc": ["TOGGLE FULLSCREEN", "'F'-KEY WILL ALSO TOGGLE FULLSCREEN"]},
			{"id": "scale", "label": "APP SCALE", "font": 2, "space": 4,
				"arrows": true,
				"desc": [": ADJUST THE APP'S SCALE",
					"CTRL(OR CTRL+SHIFT) + 'G'-KEY ALSO WORKS"]},
			{"id": "devtools", "label": "DEV TOOLS", "font": 2, "space": 4,
				"desc": ["VARIOUS DEVELOPMENT TOOLS: APP PERFORMANCE, HITBOXES, XY COORDS, ETC..."]},
			{"id": "other", "label": "OTHER", "font": 2, "space": 4,
				"desc": ["VARIOUS OTHER OPTIONS: DIALOGUE SPEED, BACKGROUND FLASH COLOR, ETC..."]},
			{"id": "rando", "label": "RANDO OPTIONS", "font": 2, "space": 4,
				"desc": ["VARIOUS RANDOMIZATION RELATED OPTIONS"]},
			{"id": "gameover", "label": "FORCE GAMEOVER", "font": 2, "space": 4,
				"desc": ["WARP TO THE CONTINUE-SAVE SCREEN",
					"NOTE: DOING THIS IS CONSIDERED A GAME OVER"]},
			{"id": "close", "label": "CLOSE", "font": 2, "space": 8,
				"desc": ["CLOSE THE OPTIONS MENU"]},
		]
	if page == Page.DEV_TOOLS:
		# DEV TOOLS page 1:1 (OptionsMenu_Create:215-280 + DevTools_update;
		# GM rows have no footer text -> short port descriptions; dim rows =
		# unported consumers, reasons in dev_flags.gd header)
		return [
			{"id": "dt_state", "label": "DEV TOOLS STATE", "font": 2, "space": 4,
				"value": "ON" if DevFlags.state else "OFF",
				"desc": ["ON: THE DEBUG KEYS OF THIS PORT WORK"]},
			{"id": "dt_default", "label": "SET ALL TO DEFAULT", "font": 2, "space": 4,
				"desc": []},
			{"id": "dt_perf", "label": "APP PERFORMANCE", "font": 2, "space": 8,
				"value": "SHOW" if DevFlags.perf else "HIDE", "desc": []},
			{"id": "dt_hb", "label": "HITBOXES", "font": 2, "space": 4,
				"value": "SHOW" if DevFlags.hitboxes else "HIDE", "desc": []},
			{"id": "dt_cs", "label": "SOLID COLLISION POINTS", "font": 2, "space": 4,
				"value": "SHOW" if DevFlags.cs_points else "HIDE", "desc": []},
			{"id": "dt_xy", "label": "XY POINTS", "font": 2, "space": 4,
				"value": "SHOW" if DevFlags.xy_points else "HIDE", "desc": []},
			{"id": "dt_cam", "label": "ORIGINAL GAME CAMERA OUTLINE", "font": 2, "space": 4,
				"value": "SHOW" if DevFlags.cam_outline else "HIDE", "desc": []},
			{"id": "dt_hp", "label": "HP", "font": 2, "space": 4,
				"value": "SHOW" if DevFlags.hp_draw else "HIDE", "desc": []},
			{"id": "dt_spro", "label": "SPRITE OUTLINES", "font": 2, "space": 4,
				"avail": false, "value": "0",
				"desc": ["GM-RENDERER-SPECIFIC: NOT PORTED"]},
			{"id": "dt_frame", "label": "APP FRAME COUNT", "font": 2, "space": 4,
				"value": "SHOW" if DevFlags.frame_count else "HIDE", "desc": []},
			{"id": "dt_exits", "label": "EXITS", "font": 2, "space": 8,
				"value": "SHOW" if DevFlags.exits_draw else "HIDE", "desc": []},
			{"id": "dt_tsolid", "label": "HIGHLIGHT SOLID TILES", "font": 2, "space": 4,
				"value": "SHOW" if DevFlags.t_solid else "HIDE", "desc": []},
			{"id": "dt_tuniq", "label": "HIGHLIGHT UNIQUE TILES", "font": 2, "space": 4,
				"avail": false, "value": "HIDE",
				"desc": ["GM TILE-METADATA-SPECIFIC: NOT PORTED"]},
			{"id": "dt_map", "label": "COMPLETE DUNGEON MAPS", "font": 2, "space": 4,
				"value": "YES" if DevFlags.map_show_all else "NO", "desc": []},
			{"id": "dt_stab", "label": "ADD ITEMS CHEAT", "font": 2, "space": 4,
				"avail": false, "value": "OFF",
				"desc": ["NOT PORTED: USE THE DEBUG PANEL (BACKSLASH)",
					"DEV TOOLS STATE MUST BE ON"]},
			{"id": "dt_dash", "label": "FASTER MOVEMENT SPEED", "font": 2, "space": 4,
				"value": "ON" if DevFlags.dash != 0 else "OFF",
				"desc": ["ON THE GROUND, HOLD THE RIGHT TRIGGER OF A GAMEPAD TO RUN FASTER",
					"DEV TOOLS STATE MUST BE ON"]},
			{"id": "dt_skipenc", "label": "SKIP RANDOM ENCOUNTERS", "font": 2, "space": 4,
				"value": "ON" if DevFlags.skip_encounters else "OFF",
				"desc": ["NO ENCOUNTERS APPEAR ON THE OVERWORLD",
					"DEV TOOLS STATE MUST BE ON"]},
			{"id": "dt_heal", "label": "SELF-HEALING", "font": 2, "space": 4,
				"value": "ON" if DevFlags.self_healing else "OFF",
				"desc": ["LINK GETS 2 HP BACK EVERY SECOND",
					"DEV TOOLS STATE MUST BE ON"]},
			{"id": "dt_palbgr", "label": "EDIT BACKGROUND COLOR", "font": 2, "space": 4,
				"avail": false, "desc": ["THE PALETTE-EDITOR TOOL IS NOT PORTED"]},
			{"id": "dt_palroom", "label": "EDIT ROOM COLORS", "font": 2, "space": 4,
				"avail": false, "desc": ["THE PALETTE-EDITOR TOOL IS NOT PORTED"]},
			{"id": "back", "label": "BACK", "font": 2, "space": 8,
				"desc": ["RETURN TO MAIN MENU"]},
		]
	# OTHER page (OptionsMenu_Create.gml:452-580 registry, the port's shipped
	# subset; descriptions verbatim)
	return [
		{"id": "flash", "label": "BACKGROUND FLASHING", "font": 2, "space": 6,
			"value": FLASH_LABELS[background_flash],
			"desc": ["WHAT COLOR THE BACKGROUND FLASHES DURING EVENTS SUCH AS: SPELL CASTING, BOSS EXPLOSIONS, ETC..."]},
		{"id": "dlg", "label": "DIALOGUE SPEED", "font": 2, "space": 6,
			"value": "%d" % (dlg_speed + 1),
			"desc": ["1 IS THE ORIGINAL GAME'S DIALOGUE SPEED"]},
		{"id": "gamefont", "label": "GAME FONT", "font": 2, "space": 6,
			"value": "FONT %d EXAMPLE TEXT" % UIFont.game_font,
			"desc": ["FONT 0 IS THE GAME'S NORMAL FONT"]},
		{"id": "hiddenexits", "label": "MARK HIDDEN OVERWORLD EXITS", "font": 2, "space": 6,
			"value": "YES" if OWHiddenExits.enabled else "NO",
			"desc": ["YES: MOST OVERWORLD TILES WITH A HIDDEN EXIT WILL BE MARKED WITH A SPARKLE ANIMATION"]},
		{"id": "hud", "label": "HUD STATE", "font": 2, "space": 6,
			"value": ["HIDE", "MINIMAL", "FULL"][hud_state],
			"desc": ["HIDE: HIDE THE HUD", "MINIMAL: ONLY ORIGINAL GAME HUD INFO",
				"FULL: EXTRA HUD INFO: QUEUED SPELL, LIVES, KEYS, NEXT LEVEL"]},
		{"id": "timer", "label": "QUEST TIMER", "font": 2, "space": 6,
			"value": "SHOW" if quest_timer_show else "HIDE",
			"desc": ["THE TIME PASSED SINCE STARTING THIS QUEST"]},
		{"id": "torch", "label": "TORCH LIGHTING", "font": 2, "space": 6,
			"value": "AUTO" if torch_lighting else "STAB",
			"desc": ["STAB: LIGHT A TORCH BY STABBING IT",
				"AUTO: LIGHT A TORCH BY TOUCHING IT"]},
		{"id": "shake", "label": "SCREEN SHAKE", "font": 2, "space": 6,
			"value": "ON" if BossDirector.screen_shake_enabled else "OFF",
			"desc": ["ON: CERTAIN ACTIONS, LIKE A BOSS EXPLODING, WILL CAUSE THE SCREEN TO SHAKE"]},
		{"id": "blackbgr", "label": "BACKGROUND COLOR BLACK ONLY", "font": 2, "space": 6,
			"value": "ON" if black_bgr else "OFF",
			"desc": ["FOR USERS WITH A GRAPHICAL ISSUE THAT CAUSES BLACK TILE ARTIFACTS IN THE BACKGROUND"]},
		{"id": "frenzy", "label": "STAB FRENZY", "font": 2, "space": 6,
			"value": "ON" if Player.mod_stab_frenzy else "OFF",
			"desc": ["ON: HOLD ATTACK TO DO A FRENZY OF STABS",
				"THE SWORD ITEM IS REQUIRED FOR THIS SKILL STAB FRENZY"]},
		{"id": "anark", "label": "ALTERNATE OVERWORLD GRAPHICS", "font": 2, "space": 6,
			"value": "ON" if OWPlayer.anarkhya_enabled else "OFF",
			"desc": ["USE CUSTOM DETAILED GRAPHICS FOR THE OVERWORLD",
				"ARTWORK BY: ANARKHYA, WYNG"]},
		{"id": "halloween", "label": "IT'S HALLOWEEN?", "font": 2, "space": 6,
			"value": "YES" if Halloween.enabled else "NO",
			"desc": ["THIS MAY BE SLIGHTLY SPOOKY"]},
		{"id": "dbljump", "label": "FEATHER ITEM(DOUBLE JUMP)", "font": 2, "space": 6,
			"value": "ON" if Player.double_jump_opt else "OFF",
			"avail": (Player.items & 134217728) != 0, "hidden": true,
			"desc": ["TURNING THIS ON GIVES THE PLAYER DOUBLE JUMP."]},
		{"id": "gee", "label": "GRAPHICS EFFECTS EDITOR", "font": 2, "space": 6,
			"desc": ["ADJUST BRIGHTNESS, SATURATION, BLOOM, BLUR, SCANLINES"]},
		{"id": "back", "label": "BACK", "font": 2, "space": 12,
			"desc": ["RETURN TO MAIN MENU"]},
	]


## Changes a row's value: the MAIN rows and the first three of OTHER with the cursor sound
## and 4 frames until the next press, the others with the confirm sound and 8.
func _adjust(row: Dictionary, dir: int) -> void:
	var soft := false
	match str(row.id):
		"snd":
			if snd_vol + dir < 0 or snd_vol + dir > 10:
				return
			snd_vol += dir
			soft = true
		"mus":
			if mus_vol + dir < 0 or mus_vol + dir > 10:
				return
			mus_vol += dir
			soft = true
		"audio_set":
			# Main_update:174-231: wrap-cycle dl_AUDIO_SETS, save the pref, swap the
			# playing room music at the same share of its length
			if AudioSets.sets().size() <= 1:
				return
			var prev := AudioSets.current
			AudioSets.cycle(dir)
			var mn := _main_node()
			if AudioSets.current != prev and mn != null and mn.has_method("music_set_changed"):
				mn.music_set_changed()
			soft = true
		"skin":
			PCSkins.cycle(dir)
			PCSkins.remember()
			RandoData.take_pc_palette()              # get_pc_skin_palette.gml:39-58
			var pmn := _main_node()
			if pmn != null and "player" in pmn and pmn.player != null:
				pmn.player._refresh_palette()
			soft = true
		"flash":
			background_flash = posmod(background_flash + dir, FLASH_COLORS.size())
			soft = true
		"dlg":
			if dlg_speed + dir < 0 or dlg_speed + dir > DLG_SPEED_MAX:
				return
			dlg_speed += dir
			soft = true
		"gamefont":
			UIFont.game_font = posmod(UIFont.game_font + dir, UIFont.GAME_FONT_COUNT)
			soft = true
		"hiddenexits":
			OWHiddenExits.enabled = not OWHiddenExits.enabled
		"hud":
			hud_state = posmod(hud_state + dir, 3)
		"timer":
			quest_timer_show = 1 - quest_timer_show
		"torch":
			torch_lighting = 1 - torch_lighting
		"shake":
			BossDirector.screen_shake_enabled = not BossDirector.screen_shake_enabled
		"blackbgr":
			black_bgr = not black_bgr
		"halloween":                                # takes effect at the next room start
			Halloween.enabled = not Halloween.enabled
		"anark":                                    # drawn from the next overworld visit on
			OWPlayer.anarkhya_enabled = not OWPlayer.anarkhya_enabled
		"frenzy":
			Player.mod_stab_frenzy = not Player.mod_stab_frenzy
		"dbljump":
			if not (Player.items & 134217728):
				return
			Player.double_jump_opt = not Player.double_jump_opt
		"dt_state":
			DevFlags.state = not DevFlags.state
			DevFlags.dev_launch = false        # OFF is off, also after --scene=
		"dt_perf":
			DevFlags.perf = not DevFlags.perf
		"dt_hb":
			DevFlags.hitboxes = not DevFlags.hitboxes
		"dt_cs":
			DevFlags.cs_points = not DevFlags.cs_points
		"dt_xy":
			DevFlags.xy_points = not DevFlags.xy_points
		"dt_cam":
			DevFlags.cam_outline = not DevFlags.cam_outline
		"dt_hp":
			DevFlags.hp_draw = not DevFlags.hp_draw
		"dt_frame":
			DevFlags.frame_count = not DevFlags.frame_count
		"dt_exits":
			DevFlags.exits_draw = not DevFlags.exits_draw
		"dt_tsolid":
			DevFlags.t_solid = not DevFlags.t_solid
		"dt_map":
			DevFlags.map_show_all = not DevFlags.map_show_all
		"dt_dash":                                  # DevDash_state = !sign(state)
			DevFlags.dash = 0 if DevFlags.dash != 0 else 1
		"dt_skipenc":
			DevFlags.skip_encounters = not DevFlags.skip_encounters
		"dt_heal":
			DevFlags.self_healing = not DevFlags.self_healing
		_:
			return
	save_prefs()
	apply_prefs(_main_node())
	_sfx("_CursorSpellMenu" if soft else "_ChooseChar")
	timer = DURATION0 if soft else DURATION1
	queue_redraw()


# ---------------- EDIT CONTROLS page (OptionsMenu_InputConfig_update) --------

func _tick_controls() -> void:
	if _editing:
		if GameInput.key_pressed(KEY_ESCAPE) or GameInput.key_pressed(KEY_BACKSPACE):
			_editing = false
			_sfx("_Stab")
			timer = DURATION1
			return
		if GP_LABELS[cursor] == "AUTODETECT":
			var dev := _pads_pressed_edge()
			if dev >= 0:
				_set_slot(dev)
				_editing = false
			return
		var btn := _joy_pressed_edge()
		if btn >= 0:
			if GameInput.gp_bind(GP_SLOTS[cursor], btn):
				save_prefs()
				_sfx("_ChooseChar")
			else:
				_sfx("_Stab")             # the same button again (:267-271)
			timer = DURATION1
			_editing = false
		return
	var back := _backout()
	if not back and _confirm(true):
		if GP_SLOTS[cursor] != "" or GP_LABELS[cursor] == "AUTODETECT":
			_sfx("_ChooseChar")
			timer = DURATION1
			_editing = true
			_joy_prev.clear()
			_snapshot_joy()               # don't bind the confirm press itself
			_pads_pressed_edge()
			return
		if GP_LABELS[cursor] == "CONTROLLER SLOT":
			_step_slot(1)
			return
		if GP_LABELS[cursor] == "SET DEFAULTS":
			GameInput.gp_set_defaults()   # gamepad_set_default (:16-20)
			save_prefs()
			_sfx("_ChooseChar")
			timer = DURATION1
		else:
			back = true
	if back:
		_to_main(DURATION1)
	elif timer2 == 0:
		var v := GameInput.cursor_v()
		var h := GameInput.cursor_h()
		if v != 0:
			cursor = posmod(cursor + (1 if v & GameInput.D else -1), GP_LABELS.size())
			_sfx("_CursorSpellMenu")
			timer2 = DURATION2
		elif h != 0 and GP_LABELS[cursor] == "CONTROLLER SLOT":
			_step_slot(1 if h & GameInput.R else -1)


## AUTO, 1, 2 ... and round again
func _step_slot(by: int) -> void:
	_set_slot(posmod(GameInput.slot_wanted + 1 + by, SLOTS + 1) - 1)


func _set_slot(dev: int) -> void:
	GameInput.slot_wanted = dev
	save_prefs()
	_sfx("_ChooseChar")
	timer = DURATION1


## A pad on which a button has just been pressed and none was held before, -1 = none
func _pads_pressed_edge() -> int:
	var now := GameInput.pads_pressed(GameInput.pads())
	var news := now.filter(func(dev: int) -> bool: return not dev in _pads_prev)
	_pads_prev = now
	return news[0] if not news.is_empty() else -1


## What stands beside the first row: the number and the name of the pad
static func slot_text(now: Array) -> String:
	if GameInput.slot_wanted < 0:
		return "AUTO (%d)" % (GameInput.gamepad_slot + 1) if GameInput.gamepad_slot in now else "AUTO"
	var n := Input.get_joy_name(GameInput.slot_wanted) if GameInput.slot_wanted in now else "(EMPTY)"
	return ("%d %s" % [GameInput.slot_wanted + 1, n]).left(17)


func _snapshot_joy() -> void:
	for b in GameInput.gp_buttons():
		if GameInput.pad_down(b):
			_joy_prev[b] = true


## The pad button newly pressed in this frame (-1 = none).
func _joy_pressed_edge() -> int:
	var hit := -1
	var now := {}
	for b in GameInput.gp_buttons():
		if GameInput.pad_down(b):
			now[b] = true
			if hit < 0 and not _joy_prev.has(b):
				hit = b
	_joy_prev = now
	return hit


# ---------------- fullscreen / scale (update_game_window_1a) ----------------

const WINDOW_PAD := 64                        # g_Create.gml:156
static var fullscreen_toggled := false        # g.Fullscreen_toggled

## update_game_window_1a.gml:37-98, ahead of this frame's Input_update2: F, or Escape in
## fullscreen; Ctrl+G and Ctrl+Shift+G; and the menu's FULLSCREEN / APP SCALE rows.
static func window_step(menus: MenuDirector) -> void:
	if fullscreen_toggled or _scale_changed:
		fullscreen_toggled = false
		_scale_changed = false
		return
	var gui := menus.gui_state if menus != null else MenuDirector.GuiState.NONE
	var id := ""
	if gui == MenuDirector.GuiState.OPTIONS and menus.options_menu.page == Page.MAIN:
		id = str(menus.options_menu._rows()[menus.options_menu.cursor].id)
	var toggle := GameInput.key_pressed(KEY_F) and not _typing_context(menus)
	if GameInput.key_pressed(KEY_ESCAPE) and fullscreen and not GameObj.engine_paused \
			and gui != MenuDirector.GuiState.OPTIONS and gui != MenuDirector.GuiState.GEE \
			and not QuitAppMenu.box_open:
		toggle = true
	if not toggle and id == "fullscreen" and GameInput.cursor_v() == 0:
		toggle = _confirm(true) or GameInput.cursor_h() != 0
	if toggle:
		fullscreen_toggled = true
		fullscreen = not fullscreen
		apply_window()
		save_prefs()
		return
	var dir := 0
	if GameInput.key_pressed(KEY_G) and Input.is_physical_key_pressed(KEY_CTRL):
		dir = -1 if Input.is_physical_key_pressed(KEY_SHIFT) else 1
	elif id == "scale" and GameInput.cursor_v() == 0:
		var h := GameInput.cursor_h()
		dir = 0 if h == 0 else (1 if h & GameInput.R else -1)
	if dir != 0 and _set_scale(_scale_now() + dir):
		_scale_changed = true
		fullscreen = false
		apply_window()
		save_prefs()


static var _scale_changed := false

## window_get_scale.gml
static func _scale_now() -> int:
	if DisplayServer.get_name() == "headless":
		return window_scale
	return roundi(DisplayServer.window_get_size().x / 480.0)


## window_set_scale.gml: one less if that does not fit the screen; false if nothing changes
static func _set_scale(v: int) -> bool:
	var n := maxi(1, absi(v))
	var scr := Vector2i(1920, 1080) if DisplayServer.get_name() == "headless" \
		else DisplayServer.screen_get_size()
	if 480 * n > scr.x - WINDOW_PAD or 270 * n > scr.y - WINDOW_PAD:
		n = maxi(1, n - 1)
	var changed := n != _scale_now()
	window_scale = n
	return changed


## Fullscreen, or a window of the chosen scale around the same middle
## (update_game_window_1a.gml:19-36).
static func apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# update_game_window_1a.gml:10-18, MouseCursor_HideVer 2
	var full := fullscreen or OS.has_feature("mobile")      # a "window" on a phone only shows its bars over the game
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if full else Input.MOUSE_MODE_VISIBLE
	if full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var size := Vector2i(480, 270) * window_scale
	var mid := DisplayServer.window_get_position() + DisplayServer.window_get_size() / 2
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(mid - size / 2)


## obj_start_Create.gml:85-86: the saved scale, or 4, as far as the screen allows
static func boot_window() -> void:
	_set_scale(window_scale)
	apply_window()


## Don't eat 'F' while the debug panel might be capturing text input.
static func _typing_context(menus: MenuDirector) -> bool:
	return menus != null and menus.is_inside_tree() \
		and menus.get_viewport().gui_get_focus_owner() != null


# =========================== prefs persistence =============================

## GM key names (save_game_pref.gml). Saved on every change.
static func save_prefs() -> bool:
	var data := {
		"_volume_sound": snd_vol,
		"_volume_music": mus_vol,
		"_Fullscreen": fullscreen,
		"_Window_Scale": window_scale,
		"_Background_Flashing": background_flash,
		"_Screen_Shake": 1 if BossDirector.screen_shake_enabled else 0,
		"_Dialogue_Speed": dlg_speed,
		"_Torch_Lighting": torch_lighting,
		"_HUD_Type": hud_state,
		"_Quest_Timer_Show": quest_timer_show,
		"_All_BGR_Black_State": 1 if black_bgr else 0,        # save_game_pref:36
		"_Game_Font": UIFont.game_font,                       # save_game_pref:14
		"_Overworld_Mark_Hidden_Exit": 1 if OWHiddenExits.enabled else 0,  # :21
		"_Halloween01": 1 if Halloween.enabled else 0,        # save_game_pref:22
		"_Cucco_Spell02_Preference": 1 if Player.cucco2_option else 0,  # :20
		"_DevDash_State": DevFlags.dash,                      # save_game_pref:34
		"_DevTools_State": 1 if DevFlags.state else 0,        # save_game_pref:32
		"_Skip_Encounters": 1 if DevFlags.skip_encounters else 0,   # the port's own
		"_Self_Healing": 1 if DevFlags.self_healing else 0,         # the port's own
		"_Debug_Overlay_State": 1 if DevFlags.perf else 0,    # save_game_pref:35
		"_Frame_Count_App_can_draw": 1 if DevFlags.frame_count else 0,  # :37
		"_Frenzy_Stab": 1 if Player.mod_stab_frenzy else 0,   # save_game_pref:19
		"_DoubleJump_State": 1 if Player.double_jump_opt else 0,  # save_game_pref:33
		"_Input_Preferences": GameInput.gp_to_prefs(),
		"_Gamepad_Slot": GameInput.slot_wanted + 1,           # the port's own; 0 = AUTO
		"_PC_Sprite_Set": PCSkins.to_prefs(),
		"_Retro_Shaders_Enabled": 1 if GeeEffects.enabled else 0,   # save_game_pref:40
		"_Retro_Shaders_Surface_Scale": GeeEffects.scale,           # save_game_pref:41
		"_Graphics_Effects_Preferences": GeeEffects.nested_prefs(), # save_game_pref:42-62
		"_Music_Set": AudioSets.current,               # save_game_pref.gml:6
		"_Audio_Random_Custom": AudioSets.to_prefs(),  # save_game_pref.gml:7
	}
	RandoData.states_to_prefs(data)                    # save_game_pref.gml:25-32
	if SaveGame._write(prefs_path, JSON.stringify(data).to_utf8_buffer(), false, false):
		return true
	push_error("%s could not be written" % prefs_path)   # no notice: no game is lost
	return false


static func load_prefs() -> void:
	var data := SaveGame.read_json(prefs_path)
	if data.is_empty():
		if not ModInfo.names.is_empty():
			PCSkins.from_prefs(0)              # what an adventure remembers is not in there
		return
	snd_vol = clampi(int(data.get("_volume_sound", 5)), 0, 10)
	mus_vol = clampi(int(data.get("_volume_music", 5)), 0, 10)
	fullscreen = bool(data.get("_Fullscreen", false))
	window_scale = maxi(1, int(data.get("_Window_Scale", 4)))
	background_flash = clampi(int(data.get("_Background_Flashing", 2)), 0, 4)
	BossDirector.screen_shake_enabled = int(data.get("_Screen_Shake", 1)) != 0
	dlg_speed = clampi(int(data.get("_Dialogue_Speed", 2)), 0, DLG_SPEED_MAX)
	torch_lighting = clampi(int(data.get("_Torch_Lighting", 1)), 0, 1)
	hud_state = clampi(int(data.get("_HUD_Type", 2)), 0, 2)
	quest_timer_show = clampi(int(data.get("_Quest_Timer_Show", 0)), 0, 1)
	black_bgr = int(data.get("_All_BGR_Black_State", 0)) != 0
	UIFont.game_font = clampi(int(data.get("_Game_Font", 0)), 0, UIFont.GAME_FONT_COUNT - 1)
	OWHiddenExits.enabled = int(data.get("_Overworld_Mark_Hidden_Exit", 0)) != 0
	# _Halloween01: an ABSENT key keeps the boot date default (load_game_pref
	# .gml:133-137 only assigns when the key exists) — do NOT default to 0
	if data.has("_Halloween01"):
		Halloween.enabled = int(data.get("_Halloween01", 0)) != 0
	Player.cucco2_option = int(data.get("_Cucco_Spell02_Preference", 1)) > 0  # load_game_pref:98-101
	DevFlags.dash = int(data.get("_DevDash_State", 0))
	DevFlags.state = int(data.get("_DevTools_State", 0)) != 0
	DevFlags.skip_encounters = int(data.get("_Skip_Encounters", 0)) != 0
	DevFlags.self_healing = int(data.get("_Self_Healing", 0)) != 0
	DevFlags.perf = int(data.get("_Debug_Overlay_State", 0)) != 0
	DevFlags.frame_count = int(data.get("_Frame_Count_App_can_draw", 0)) != 0
	Player.mod_stab_frenzy = int(data.get("_Frenzy_Stab", 0)) != 0
	Player.double_jump_opt = int(data.get("_DoubleJump_State", 0)) != 0
	RandoData.states_from_prefs(data)
	GameInput.gp_from_prefs(data.get("_Input_Preferences"))
	GameInput.slot_wanted = clampi(int(data.get("_Gamepad_Slot", 0)), 0, 16) - 1
	GeeEffects.enabled = int(data.get("_Retro_Shaders_Enabled", 0)) != 0
	GeeEffects.scale = clampi(int(data.get("_Retro_Shaders_Surface_Scale", 2)), 2, 4)
	GeeEffects.load_nested(data.get("_Graphics_Effects_Preferences"))
	# RESTORE DEFAULTS = the values present at boot, NOT factory constants
	# (GraphicsEffectsEditor_Create.gml:131,154 snapshots col8 = the loaded col5)
	GeeEffects.snapshot_boot()
	PCSkins.from_prefs(int(data.get("_PC_Sprite_Set", 0)))
	# _Music_Set (load_game_pref.gml:35-38): keep only a known set key
	var ms := str(data.get("_Music_Set", "_Default"))
	AudioSets.current = "_Default"
	for s in AudioSets.sets():
		if str(s.key) == ms:
			AudioSets.current = ms
			break
	AudioSets.from_prefs(data.get("_Audio_Random_Custom"))


## Push the loaded/changed prefs into their consumers. `mn` = main (may be
## null in probes). GM applies each in its own row handler; the port funnels
## them here so boot-load and row-edit share one path.
static func apply_prefs(mn: Node) -> void:
	Torch.lighting_method = torch_lighting
	if mn != null and mn.has_method("_apply_backdrop"):
		mn._apply_backdrop()                # BLACK BGR repaint (update_Pallete_1a runs per frame in GM)
	HUD.hud_state = hud_state
	GeeEffects.apply(mn)          # retro-shader uniforms/visibilities + the
	                              # DETAIL presentation flip (GEE plan G1)
	GameAudio.sfx_gain = snd_vol / 10.0           # audio_group gain vol/10
	if mn != null and mn.has_method("apply_music_volume"):
		# music group gain vol/10 x the track's add_sound_data volume (Phase D)
		mn.apply_music_volume()


# ============================== drawing ====================================

## OptionsMenu_Draw.gml
func _draw() -> void:
	if win_rows <= 0:
		return
	var w := win_clms * 8
	var win_yb := win_rows * 8
	draw_rect(Rect2(win_x + 2, 2, w - 4, win_yb - 4), Color(0, 0, 0, 0.9))
	var ts := Palette.recolored(Palette.MENU_TILES, PI_MENU1)
	var divider := page in [Page.MAIN, Page.OTHER, Page.DEV_TOOLS, Page.RANDO]
	for i in win_rows:
		for j in win_clms:
			var side := j == 0 or j == win_clms - 1
			var t := -1
			if divider and i == win_rows_max - 6 and not side:
				t = 0
			elif i > 0 and i < win_rows_max - 1:
				t = 1 if side else -1
			else:
				t = 2 if side else 0
			if t >= 0:
				draw_texture_rect_region(ts, Rect2(win_x + (j << 3), i << 3, 8, 8),
					Rect2(t << 3, 16, 8, 8))
	var title := "-OPTIONS-"
	match page:
		Page.OTHER: title = "-OTHER-"
		Page.DEV_TOOLS: title = "-DEV TOOLS-"
		Page.RANDO: title = "-RANDO OPTIONS-"
		Page.CONTROLS: title = "-EDIT CONTROLS-"
		Page.AUDIO_CUSTOM: title = "-CUSTOMIZE RANDOM AUDIO-"
	if 16 < win_yb - 8:
		_text8(win_x + (w >> 1) - title.length() * 4, 8, title, PI_MENU1)
	match page:
		Page.CONTROLS: _draw_controls(win_yb)
		Page.AUDIO_CUSTOM: _draw_audio_custom()
		_: _draw_rows(win_yb)


## FONT1 is picked in Create, before the preferences are read: always the first game font.
func _text8(x: int, y: int, text: String, pal: Array) -> void:
	var font := UIFont.game_font
	UIFont.game_font = 0
	UIFont.draw_2slot(self, x, y, text, pal[0], pal[2])
	UIFont.game_font = font


func _draw_cursor(yt: int, fh: int) -> void:
	draw_texture(Palette.recolored("res://assets/ui/spr_menu_bottle_icon_0.png", PI_MENU1),
		Vector2(win_x + 10, yt + (fh >> 1) - 4))


## The gap above a row. DEV TOOLS has one row more than GM's 19, whose last one already ran into the
## text box, so its rows stand 1 px closer (GM: 4, 8 between the groups).
func _row_space(r: Dictionary) -> int:
	var n := int(r.get("space", 4))
	if page == Page.DEV_TOOLS:                 # closer together, for the two rows of the port's own
		n -= 1 if n <= 4 else 3
	return n


## OptionsMenu_Draw_Main.gml, _Draw_Other.gml, _Draw_DevTools.gml, _Draw_RandoOptions.gml
func _draw_rows(win_yb: int) -> void:
	var rows := _rows()
	var yt := 22 if page == Page.MAIN else 20
	for i in rows.size():
		var r: Dictionary = rows[i]
		var avail: bool = r.get("avail", true)
		if not avail and r.get("hidden", false):
			continue
		yt += _row_space(r)
		var fh := 8 if int(r.get("font", 2)) == 1 else 6
		if yt + fh >= win_yb:
			break
		var pal: Array = PI_MENU1 if i == cursor else PI_MENU2
		var col: Color = pal[0]
		if not avail:
			col = PI_DARK2[0] if page == Page.RANDO else pal[0].darkened(0.45)
		match str(r.id):
			"snd", "mus":
				_draw_volume_row(r, yt, pal)
			"audio_set":
				var nm := "AUDIO SET: " + AudioSets.set_display(AudioSets.current)
				if AudioSets.current == "_RandomCustom":
					nm += " (PRESS START)"
				UIFont.draw_small(self, text_xl, yt, nm, col)
			"skin":
				_draw_skin_row(yt, win_yb, col)
			"fullscreen":
				UIFont.draw_small(self, text_xl, yt, str(r.label), col)
				_draw_value(yt, "FULLSCREEN" if fullscreen else "WINDOWED", col)
			"scale":
				UIFont.draw_small(self, text_xl, yt, str(r.label), col)
				if not fullscreen:
					_draw_value(yt, "X%d (%dX%d)" % [window_scale, 480 * window_scale,
						270 * window_scale], col)
			"flash":
				UIFont.draw_small(self, text_xl, yt, str(r.label), col)
				if background_flash == 0:
					_draw_value(yt, "NONE", PI_MENU1[0])
				else:
					draw_rect(Rect2(text_xr - 24, yt - 1, 24, 8), DeathScreen.FLASH_SEQ[
						GameObj.gcounter0 & 3] if background_flash == 1
						else FLASH_COLORS[background_flash])
			"gamefont":
				UIFont.draw_small(self, text_xl, yt, str(r.label), col)
				var ex := str(r.value)
				UIFont.draw_2slot(self, text_xr - ex.length() * 8, yt, ex, pal[0], pal[2])
			_:
				UIFont.draw_small(self, text_xl, yt, str(r.label), col)
				_draw_value(yt, str(r.get("value", "")), col)
		if i == cursor:
			_draw_cursor(yt, fh)
		yt += fh
		if str(r.id) == "skin":
			yt += 48                           # _skin_sprite_yb
	# the footer
	if info_yt + 6 >= win_yb:
		return
	var iy := info_yt
	var desc: Array = rows[cursor].get("desc", [])
	var info_xl := text_xl
	if str(rows[cursor].id) == "map_keys":             # the two map items ahead of the text
		var org: Array = Palette.mob_colors("ORG", GameObj.dungeon_scene).slice(0, 4).map(
			func(c): return Color(str(c)))
		for m in 2:
			draw_texture(Palette.recolored("res://assets/items/spr_Item_Map_2%s_0.png" % "ab"[m],
				org), Vector2(win_x + 9 + m * 10, iy))
		info_xl = maxi(win_x + 30, text_xl)
	for d in desc.size():
		if iy + 6 >= win_yb:
			break
		var ix := info_xl
		if d == 0 and rows[cursor].get("arrows", false):
			_draw_arrows(ix, iy, 14, PI_MENU1)
			ix += 23
		iy = int(UIFont.draw_small_wrapped(self, ix, info_xr, iy, str(desc[d]), PI_MENU1[0])) + 4


func _draw_value(yt: int, v: String, col: Color) -> void:
	UIFont.draw_small(self, text_xr - v.length() * 6, yt, v, col)


## ARROW_SPRITE to the left and, `gap` further, to the right
func _draw_arrows(x: int, y: int, gap: int, pal: Array) -> void:
	var ar := Palette.recolored("res://assets/ui/spr_arrow_1b_0.png", pal)
	draw_texture_rect(ar, Rect2(x, y - 1, -8, 8), false)
	draw_texture(ar, Vector2(x + gap, y - 1))


## OptionsMenu_Draw_Main.gml:119-176: name, makers and the walking figure
func _draw_skin_row(yt: int, win_yb: int, col: Color) -> void:
	UIFont.draw_small(self, text_xl, yt, "PLAYER SKIN %d/%d: %s" % [PCSkins.current + 1,
		PCSkins.count(), PCSkins.skin_name(PCSkins.current)], col)
	var by_x := text_xl + 48
	var by_y := yt + 10
	UIFont.draw_small(self, by_x, by_y, "BY: ", col)
	var parts := PCSkins.creator(PCSkins.current).split(", ")
	for pi in parts.size():
		UIFont.draw_small(self, by_x + 24, by_y,
			parts[pi] + (", " if pi < parts.size() - 1 else ""), col)
		by_y += 8
	if yt + 30 + 32 < win_yb:
		var pv := _skin_preview_tex(PCSkins.current, 2 + ((_frames / 4) % 3))
		if pv != null:                         # WALK1..3, centred on (24, 24)
			draw_texture(pv, Vector2(text_xl - 8, yt - 2))


## OptionsMenu_Draw_InputConfig.gml: while a button is waited for, the other rows go dark.
func _draw_controls(win_yb: int) -> void:
	var yt := 32
	for i in GP_LABELS.size():
		if GP_LABELS[i] == "AUTODETECT":
			yt += 8
		if yt + 6 >= win_yb:
			break
		var pal: Array = PI_MENU1 if i == cursor else (PI_DARK2 if _editing else PI_MENU2)
		UIFont.draw_small(self, text_xl, yt, GP_LABELS[i], pal[0])
		var val := ""
		if GP_SLOTS[i] != "":
			val = GameInput.gp_name(GameInput.gp[GP_SLOTS[i]])
		elif GP_LABELS[i] == "CONTROLLER SLOT":
			val = slot_text(GameInput.pads())
		elif GP_LABELS[i] == "AUTODETECT" and _editing and i == cursor:
			val = "PRESS A BUTTON"
		UIFont.draw_small(self, text_xl + 16 * 6, yt, val, pal[0])
		if i == cursor:
			_draw_cursor(yt, 6)
		yt += 12


# ============ CUSTOMIZE RANDOM AUDIO page (Phase D) ==========================
# GM sources: OptionsMenu_AudioCustom_update.gml (inputs/toggles/preview),
# OptionsMenu_Draw_AudioCustom.gml (scrolled list + indicators + footer),
# OptionsMenu_AudioCustom_refresh_indicator_states.gml (3-state rollups).
# INDEX-SPACE NOTE (faithful GM quirk): every toggle here writes Qualified
# keys by the RAW _Track_Music index; the RANDOM-CUSTOM resolver reads them
# by the UNIQUE-track index (get_audio_theme_track_random.gml) — they differ
# on the 14 themes with duplicate registrations.

func _ac_rows() -> Array:      # ["BACK","TOGGLE ALL","TOGGLE SETS", themes...]
	return ["BACK", "TOGGLE ALL", "TOGGLE SETS"] \
		+ (AudioSets.db().get("music_themes", []) as Array)


func _ac_theme(row: int) -> String:
	var mt: Array = AudioSets.db().get("music_themes", [])
	var i := row - AC_THEMES
	return str(mt[i]) if i >= 0 and i < mt.size() else ""


## per-track indicator (0/2) by _Track_Music index (refresh_indicator:24-52)
func _ac_track_state(theme: String, j: int) -> int:
	return 2 if int(AudioSets.qualified.get("%s%X" % [theme, j + 1], 1)) != 0 else 0


## theme rollup: 0 all-off / 1 partial / 2 all-on (refresh_indicator:57-67)
func _ac_theme_state(theme: String) -> int:
	var on := 0
	var n := AudioSets.music_tracks(theme).size()
	for j in n:
		if _ac_track_state(theme, j) == 2:
			on += 1
	if n == 0 or on == 0:
		return 0
	return 2 if on == n else 1


func _ac_set_state(set_key: String) -> int:
	var on := 0
	var n := 0
	for theme in AudioSets.db().get("music_themes", []):
		var tracks := AudioSets.music_tracks(str(theme))
		for j in tracks.size():
			if str(tracks[j].set) != set_key:
				continue
			n += 1
			if _ac_track_state(str(theme), j) == 2:
				on += 1
	if n == 0 or on == 0:
		return 0
	return 2 if on == n else 1


func _ac_all_state() -> int:
	var on := 0
	var n := 0
	for theme in AudioSets.db().get("music_themes", []):
		var c := AudioSets.music_tracks(str(theme)).size()
		n += c
		for j in c:
			if _ac_track_state(str(theme), j) == 2:
				on += 1
	if n == 0 or on == 0:
		return 0
	return 2 if on == n else 1


## GM toggle rule (:119-121): partial/off -> ON(2), full -> OFF(0).
func _ac_toggle_theme(theme: String, target: int) -> void:
	for j in AudioSets.music_tracks(theme).size():
		AudioSets.qualified["%s%X" % [theme, j + 1]] = 1 if target == 2 else 0


func _ac_sub_count() -> int:
	if ac_open == AC_TOGGLE_SET:
		return AudioSets.sets().size() - 2      # AudioSets_COUNT excl RANDOM rows
	if ac_open >= AC_THEMES:
		return AudioSets.music_tracks(_ac_theme(ac_open)).size()
	return 0


func _ac_stop_preview() -> void:
	if not _ac_preview:
		return
	_ac_preview = false
	var mn := _main_node()
	if mn != null and "music_player" in mn and mn.music_player != null:
		mn.music_player.stop()


func _tick_audio_custom() -> void:
	var mn := _main_node()
	var start := GameInput.pause_pressed
	var a_btn := GameInput.jump_pressed
	var backout := _backout()
	if GameInput.other2_pressed or GameInput.key_pressed(KEY_SPACE):      # :8-30
		if _ac_preview:
			_ac_stop_preview()
			timer = DURATION1
		elif ac_open == ac_cursor and ac_cursor >= AC_THEMES and mn != null:
			var tracks := AudioSets.music_tracks(_ac_theme(ac_cursor))
			var s = mn._load_music_stream(str(tracks[ac_cursor2].file), true) \
				if ac_cursor2 < tracks.size() else null
			if s != null:
				mn._music_body_vol = float(tracks[ac_cursor2].get("vol", 1.0))
				mn.apply_music_volume()
				mn.music_player.stream = s
				mn.music_player.play()
				_ac_preview = true
				timer = DURATION1
		return
	if timer2 == 0 and (GameInput.magic_pressed
			or GameInput.pressed & (GameInput.D | GameInput.U)):          # :32-74
		var v := 1 if GameInput.magic_pressed or GameInput.pressed & GameInput.D else -1
		if ac_open == ac_cursor:
			var n := _ac_sub_count()
			if n > 1:
				_ac_stop_preview()
				ac_cursor2 = posmod(ac_cursor2 + v, n)
		else:
			ac_cursor2 = 0
			ac_cursor = posmod(ac_cursor + v, _ac_rows().size())
		_sfx("_CursorSpellMenu")
		timer2 = DURATION2
		return
	if backout and ac_cursor != AC_BACK and ac_open == -1:                # :76-82
		_sfx("_Stab")
		timer = DURATION1
		ac_cursor = AC_BACK
		return
	if ac_cursor == AC_BACK:
		if a_btn or start or backout:        # the room's own music again (:91-103)
			_ac_stop_preview()
			if mn != null and mn.has_method("_resume_room_body"):
				mn._resume_room_body()
			ac_cursor = 0
			_to_main(DURATION1)
		return
	if ac_cursor == AC_TOGGLE_ALL:
		if start:
			var target := 2 if _ac_all_state() < 2 else 0
			for theme in AudioSets.db().get("music_themes", []):
				_ac_toggle_theme(str(theme), target)
			_ac_done(true)
		return
	if ac_open == ac_cursor:
		if start and ac_cursor == AC_TOGGLE_SET:
			var sk := str(AudioSets.sets()[ac_cursor2].key)
			var target := 2 if _ac_set_state(sk) < 2 else 0
			for theme in AudioSets.db().get("music_themes", []):
				var tracks := AudioSets.music_tracks(str(theme))
				for j in tracks.size():
					if str(tracks[j].set) == sk:
						AudioSets.qualified["%s%X" % [str(theme), j + 1]] = \
							1 if target == 2 else 0
			_ac_done(true)
		elif start:
			var dk := "%s%X" % [_ac_theme(ac_cursor), ac_cursor2 + 1]
			AudioSets.qualified[dk] = 0 if int(AudioSets.qualified.get(dk, 1)) != 0 else 1
			_ac_done(true)
		elif GameInput.pressed & GameInput.L or backout:
			_ac_stop_preview()
			ac_cursor2 = 0
			ac_open = -1
			_ac_done(false)
	elif start and ac_cursor >= AC_THEMES:
		var th := _ac_theme(ac_cursor)
		_ac_toggle_theme(th, 2 if _ac_theme_state(th) < 2 else 0)
		_ac_done(true)
	elif GameInput.pressed & GameInput.R or a_btn:
		ac_cursor2 = 0
		ac_open = ac_cursor
		_ac_done(false)


func _ac_done(changed: bool) -> void:
	if changed:
		save_prefs()
	_sfx("_ChooseChar")
	timer = DURATION1


## The box left of a line at `x`: 6x6 C_GRY2, a dot in it = some of them, filled = all.
func _draw_ac_indicator(x: int, y: int, state: int) -> void:
	if state == 1:
		draw_rect(Rect2(x - 7, y + 2, 2, 2), C_WHT2)
	elif state == 2:
		draw_rect(Rect2(x - 8, y + 1, 4, 4), C_WHT1)
	for r in [Rect2(x - 9, y, 6, 1), Rect2(x - 9, y + 5, 6, 1),
			Rect2(x - 9, y + 1, 1, 4), Rect2(x - 4, y + 1, 1, 4)]:
		draw_rect(r, C_GRY2)


func _ac_label(i: int) -> String:
	if i < AC_THEMES:
		return str(_ac_rows()[i])
	var d = AudioSets.db().get("themes", {}).get(_ac_theme(i), {}).get("desc")
	return _ac_theme(i) if d == null or str(d).is_empty() else str(d)


## OptionsMenu_Draw_AudioCustom.gml
func _draw_audio_custom() -> void:
	const PITCH := 12                                    # _DIST1
	const TOP := 24                                      # _ScrollArea_YT
	const BOTTOM := 218                                  # _ScrollArea_YB
	const Y_MAX := BOTTOM - 6                            # _Text_Y_MAX
	var w := win_clms << 3
	for i in range(1, win_clms - 1):                     # drawn without a palette
		draw_texture_rect_region(load(Palette.MENU_TILES),
			Rect2(win_x + (i << 3), info_yt - 9, 8, 8), Rect2(0, 16, 8, 8))
	var blink := (GameObj.gcounter0 & 63) < 21
	var x1 := win_x + 24
	var x2 := x1 + 20
	var n_rows := _ac_rows().size()
	var y0 := GameObj.gm_clamp(
		TOP + (((BOTTOM - TOP) / PITCH) >> 1) * PITCH
			- (ac_cursor + (ac_cursor2 if ac_open != -1 else 0)) * PITCH,
		Y_MAX - (_ac_sub_count() + n_rows) * PITCH, TOP)
	for i in n_rows:
		if i == AC_THEMES:
			var ly := y0 + 2
			if ly >= TOP and ly <= BOTTOM - 1:
				draw_rect(Rect2(win_x + 18, ly, w - 36, 1), C_GRY2)
			y0 += PITCH
		if y0 >= TOP and y0 <= Y_MAX:
			UIFont.draw_small(self, x1, y0, _ac_label(i),
				PI_DARK2[0] if ac_open != -1 and ac_open != i else PI_MENU1[0])
			if i == AC_TOGGLE_ALL:
				_draw_ac_indicator(x1, y0, _ac_all_state())
			elif i >= AC_THEMES:
				_draw_ac_indicator(x1, y0, _ac_theme_state(_ac_theme(i)))
			if i == ac_cursor and (ac_open != -1 or not blink):
				draw_texture(Palette.recolored("res://assets/ui/spr_arrow_6_%s_0.png"
					% ("dwn" if ac_open == i else "rgt"),
					PI_DARK2 if ac_open == i else PI_MENU1), Vector2(x1 - 17, y0 - 1))
		y0 += PITCH
		if ac_open == i:
			for j in _ac_sub_count():
				if y0 >= TOP and y0 <= Y_MAX:
					var set_key := str(AudioSets.sets()[j].key) if i == AC_TOGGLE_SET \
						else str(AudioSets.music_tracks(_ac_theme(i))[j].set)
					UIFont.draw_small(self, x2, y0, AudioSets.set_display(set_key),
						C_WHT2 if j == ac_cursor2 else C_GRY1)
					_draw_ac_indicator(x2, y0, _ac_set_state(set_key) if i == AC_TOGGLE_SET
						else _ac_track_state(_ac_theme(i), j))
					if j == ac_cursor2 and not blink:
						draw_texture(Palette.recolored("res://assets/ui/spr_arrow_6_rgt_0.png",
							PI_MENU1), Vector2(x2 - 17, y0 - 1))
				y0 += PITCH
		if y0 > Y_MAX:
			break
	# the three lines of keys
	var ix := win_x + 10
	var iy := info_yt
	var on_theme := ac_cursor >= AC_THEMES
	var has_sub := on_theme or ac_cursor == AC_TOGGLE_SET
	var t1 := "START: "
	var c1 := C_WHT2
	if ac_cursor == AC_BACK:
		t1 += "BACK"
	elif ac_cursor == AC_TOGGLE_ALL:
		t1 += "TOGGLE ALL TRACKS"
	elif ac_cursor == AC_TOGGLE_SET and ac_open == -1:
		t1 += "---"
		c1 = C_GRY2
	elif ac_cursor == AC_TOGGLE_SET:
		t1 += "TOGGLE ALL TRACKS FOR '%s'" \
			% AudioSets.set_display(str(AudioSets.sets()[ac_cursor2].key))
	elif ac_open != -1:
		t1 += "TOGGLE TRACK"
	else:
		t1 += "TOGGLE ALL TRACKS FOR '%s'" % _ac_label(ac_cursor)
	UIFont.draw_small(self, ix, iy, t1, c1, 3)
	iy += 9
	UIFont.draw_small(self, ix, iy, "XBOX-Y/SPACEBAR: " + ("PLAY TRACK" if on_theme else "---"),
		C_WHT1 if on_theme else C_GRY2, 3)
	iy += 9
	var c3 := C_WHT1 if has_sub else C_GRY2
	_draw_arrows(ix - 1, iy, 16, PI_MENU1 if has_sub else PI_DARK2)
	UIFont.draw_small(self, ix + 8, iy, ",", c3, 3)
	UIFont.draw_small(self, ix + 24, iy, ": " + ("OPEN/CLOSE SUB-MENU" if has_sub else "---"),
		c3, 3)


## OptionsMenu_Draw_Main.gml:62-89: "SOUND +++++..... 5", the plus signs filled in
func _draw_volume_row(r: Dictionary, yt: int, pal: Array) -> void:
	var lvl := snd_vol if str(r.id) == "snd" else mus_vol
	_text8(text_xl, yt, str(r.label) + "+".repeat(lvl) + ".".repeat(10 - lvl)
		+ (" " if (1 + lvl) < 10 else "") + str(lvl), pal)
	for k in lvl:
		draw_rect(Rect2(text_xl + (str(r.label).length() + k) * 8 + 1, yt + 1, 6, 6), pal[0])


## Skin preview composite (draw_pc_skin through PI_PC1): blend the shield/
## body/sword cells of `col` in Link's colours of the moment.
static var _skin_pv := {}
static func _skin_preview_tex(idx: int, col: int) -> Texture2D:
	var items_var: int = Player.items & (4096 | 32768)
	var key := [idx, col, items_var, Player.palette_colors(0, false)]
	if not _skin_pv.has(key):
		var tex := PCSkins.texture(idx)
		if tex == null:
			return null
		var sheet := tex.get_image()
		var cell := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for row in PCSkins.rows_for(Player.items):
			cell.blend_rect(sheet, Rect2i(col * 64, int(row) * 64, 64, 64), Vector2i.ZERO)
		_skin_pv[key] = PauseMenu._pc_baked(cell)
	return _skin_pv[key]


func _main_node() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	return tree.current_scene if tree != null else null


func _sfx(theme: String) -> void:
	if Svc.audio != null:
		Svc.audio.play(theme)
