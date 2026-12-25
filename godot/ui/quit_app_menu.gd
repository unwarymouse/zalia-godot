class_name QuitAppMenu
extends Control
## GM QuitAppMenu (obj) — the app-quit combo + the CONTINUE-SAVE confirm box.
## Sources (extracted/code): update_QuitAppMenu.gml (the per-frame poll +
## the OPEN/CLOSE FSM), QuitAppMenu_Create.gml (texts, CLMS/ROWS, the frame
## TSRC rows), QuitAppMenu_Draw.gml (the 525 fill + TSRC ring + YES/NO cursor),
## QuitAppMenu_udp.gml (box geometry + the row-reveal), QuitAppMenu_trigger_open
## .gml (gui_state -> QUIT_APP), Menu_Create.gml (Y_BASE = 46), Input_Create.gml
## (GP_Other5/6 = gp_shoulderlb/rb = LT/RT, GP_Magic = gp_select, GP_Other1 =
## gp_face2, GP_Pause = gp_start).
##
## Pumped once per frame from main._physics_process (the GM global-step slot);
## while OPEN it freezes the sim (main returns early) mirroring GM's
## gui_state_QUIT_APP freeze. The combo (LT + RT + SELECT held, or ESC pressed)
## quits the app at the title / file-select screens (game_end) and opens the box
## in the side-scroll "A" rooms (never on the overworld, room_type "C"); CONFIRM on YES applies the GATED game-over
## penalty and routes to the ContinueSave screen (the same tail the OptionsMenu
## FORCE GAMEOVER row uses).
##
## The title and file select never open the box: the combo quits from there directly.

# --- context the pump passes each frame (mirrors update:14 room/gui gate) ---
enum Ctx { NONE, QUIT_APP, BOX }   # NONE=no open; QUIT_APP=title/fsel; BOX=A room

# --- Create.gml constants (verbatim) ---
const TEXT_CONFIRM := "GO TO THE CONTINUE-SAVE SCREEN?"   # Create:18
const TEXT_WARNING := "THIS IS CONSIDERED A GAME OVER."   # Create:19
const ROWS := 10                                          # Create:24
static var CLMS := maxi(TEXT_CONFIRM.length(), TEXT_WARNING.length()) + 4  # Create:22-23 (=35)
const ANIM_FRAMES_DEF := ROWS >> 1                        # Create:25 (=5)
const Y_BASE := 46                                        # Menu_Create.gml:3
const CELL := 8
# dl_MenuFrame_TSRC out of ts_Menu01: hbar 0x20 / vbar 0x21 / corner 0x22
# (same trio level_up_menu.gd / options_menu.gd draw); the QuitAppMenu frame
# rows are corner+hbar+corner on row 0 / ROWS-1, vbar edges between
# (Create:30-46 _TSRC_DATA1/2/3).
const FRAME_TSRC := [0x20, 0x21, 0x22]

# --- FSM sub-states (Create:7-17; OPENING2/CLOSING2 exist in GM but the FSM
# never enters them — kept for a 1:1 index map) ---
enum Sub { IDLE_CLOSED, OPENING1, OPENING2, OPENING_ANIM, OPEN1,
	CLOSING1, CLOSING2, CLOSING_ANIM, CLOSING3 }

var sub: int = Sub.IDLE_CLOSED
var timer := 0
var anim_frame := 0
var cnt_draw_rows := 0
var cursor_option := 0          # 0 = NO (Create:20; the cursor starts on NO)
var will_go_to_continuesave := 0
var drawX := 0
var drawY := 0

var mn: Node = null             # main (backdrop_color, force_continue_save)

static var box_open := false    # g.gui_state == g.gui_state_QUIT_APP

# --- probe test hooks (drive the OPEN1 FSM without real hardware input) ---
static var test_confirm := false
static var test_cancel := false
static var test_toggle := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return sub != Sub.IDLE_CLOSED


## update_QuitAppMenu.gml — pumped every frame. `ctx` = the pump's room/gui
## gate (main mirrors update:14). Returns true while the menu owns the frame
## (open / animating / just-triggered) so main freezes the sim.
func tick(ctx: int) -> bool:
	match sub:
		Sub.IDLE_CLOSED:
			will_go_to_continuesave = 0
			if timer > 0:
				timer -= 1
				return false
			# combo LT+RT+SELECT held, or ESC pressed (update:16-20)
			var qual := _combo_held()
			if GameInput.key_pressed(KEY_ESCAPE) and not OptionsMenu.fullscreen_toggled:
				qual = true
			if qual and ctx == Ctx.QUIT_APP:
				_game_end()               # update:23-27 game_end() at title/fsel
				return true
			elif qual and ctx == Ctx.BOX:
				_trigger_open()           # update:30 QuitAppMenu_trigger_open()
				return true
			return false
		Sub.OPENING1:
			if timer > 0:
				timer -= 1
				return true
			_sfx("_OpenGUI")              # update:43
			timer = 2
			sub = Sub.OPENING_ANIM
			return true
		Sub.OPENING_ANIM:
			if timer > 0:
				timer -= 1
				return true
			_udp()                        # update:53
			anim_frame += 1
			if anim_frame == ANIM_FRAMES_DEF:
				timer = 0
				sub = Sub.OPEN1
			queue_redraw()
			return true
		Sub.OPEN1:
			if timer > 0:
				timer -= 1
				return true
			_udp()
			var confirm := GameInput.pause_pressed or test_confirm
			var cancel := GameInput.other1_pressed or GameInput.key_pressed(KEY_ESCAPE) \
				or test_cancel
			if confirm or cancel:
				if confirm and cursor_option != 0:      # YES (update:72)
					# in-game (the title/fsel arm is unreachable): the GATED
					# penalty tail + the ContinueSave route (update:80-106,158-161)
					anim_frame = 0
					cnt_draw_rows = 0
					cursor_option = 0
					apply_gameover_penalty()
					if mn != null and "player" in mn and mn.player != null:
						mn.player._shown = false      # can_draw_self = 0
						mn.player.queue_redraw()
						mn.stop_music()               # Audio.mus_rm_body = 0
					will_go_to_continuesave = 1
				timer = 0
				sub = Sub.CLOSING1
				queue_redraw()
				return true
			# toggle: vertical dir OR Magic/SELECT pressed (update:113-118)
			if GameInput.cursor_v() != 0 or GameInput.magic_pressed or test_toggle:
				cursor_option ^= 1
				_sfx("_CursorSpellMenu")
				queue_redraw()
			return true
		Sub.CLOSING1:
			if timer > 0:
				timer -= 1
				return true
			_udp()
			_sfx("_OpenGUI")              # update:127
			timer = 0
			sub = Sub.CLOSING_ANIM
			return true
		Sub.CLOSING_ANIM:
			if timer > 0:
				timer -= 1
				return true
			if anim_frame != 0:           # update:137-146
				_udp()
			else:
				timer = 0
				sub = Sub.CLOSING3
			anim_frame -= 1
			queue_redraw()
			return true
		Sub.CLOSING3:
			if timer > 0:
				timer -= 1
				return true
			anim_frame = 0
			cnt_draw_rows = 0
			cursor_option = 0
			var menus := _menus()
			if menus != null:                           # update:157, before the way out
				menus.leave_for_quit_box(will_go_to_continuesave != 0)
			if will_go_to_continuesave != 0:            # update:158-161 room_goto_(7)
				if mn != null and mn.has_method("force_continue_save"):
					mn.force_continue_save()
			will_go_to_continuesave = 0
			timer = 0
			sub = Sub.IDLE_CLOSED
			box_open = false
			queue_redraw()
			return true
	return true


## QuitAppMenu_trigger_open.gml — gui_state -> QUIT_APP, start the open anim.
func _trigger_open() -> void:
	anim_frame = 0
	cnt_draw_rows = 0
	timer = 0
	sub = Sub.OPENING1
	box_open = true
	visible = true
	var menus := _menus()
	if menus != null:
		menus.hide_menus()
	queue_redraw()


func _menus() -> MenuDirector:
	return mn._menus if mn != null and "_menus" in mn else null


## Probe hook: open the box straight into the animation (bypasses the combo).
func force_trigger_open() -> void:
	_trigger_open()


func _game_end() -> void:
	get_tree().quit()               # GM game_end() (update:25)


## update_QuitAppMenu.gml:97-104 — the GATED game-over penalty (shared with the
## OptionsMenu FORCE GAMEOVER row). Absent `_ForceQuitPenalty` => ON (only a
## present 0 skips, update:97-98 `is_undefined(_val) || _val`). f.xp =
## round(xp * mod_Gameover_XP_PENALTY[=0.25], init_mod_control_props.gml:48) with
## GM banker's round, clamp 0..9999; f.death_count += lives; lives = 0.
static func apply_gameover_penalty() -> void:
	if SaveGame.setting("_ForceQuitPenalty", 1) != 0:
		Player.xp = clampi(gm_round(Player.xp * 0.25), 0, 9999)
	Player.death_count += Player.lives
	Player.lives = 0


## GM `round` = round-half-to-even (banker's) — same semantics as
## rando_gen.gd _gm_round; replicated here so this lane owns no rando import.
static func gm_round(x: float) -> int:
	var f := floorf(x)
	var frac := x - f
	if absf(frac - 0.5) < 0.000001:
		var lo := int(f)
		return lo if lo % 2 == 0 else lo + 1
	return roundi(x)


## QuitAppMenu_udp.gml — box top-left + the row-reveal count.
func _udp() -> void:
	drawX = 240 - ((CLMS >> 1) << 3)      # viewXC(240) - ((CLMS>>1)<<3)
	drawY = Y_BASE                         # viewYT(0) + Y_BASE
	if anim_frame == ANIM_FRAMES_DEF:
		cnt_draw_rows = ROWS
	else:
		cnt_draw_rows = anim_frame << 1


# ---------------- raw input (own edges; GM Input.* equivalents) -------------

## GP_Other5 + GP_Other6 + GP_Magic held (update_QuitAppMenu.gml:16): both triggers and Select
func _combo_held() -> bool:
	return GameInput.other_held(5) and GameInput.other_held(6) \
		and GameInput.pad_down(GameInput.gp["magic"])


func _sfx(theme: String) -> void:
	if Svc.audio != null:
		Svc.audio.play(theme)


# ------------------------------- drawing ------------------------------------

func _draw() -> void:
	if cnt_draw_rows <= 0:               # QuitAppMenu_Draw:1-4 exit if no rows
		return
	var w := CLMS * CELL
	var h := cnt_draw_rows * CELL
	# 525 fill tinted background_colour = the scene backdrop (Draw:5)
	var fill := Color.BLACK
	if mn != null and "backdrop_color" in mn:
		fill = mn.backdrop_color
	draw_rect(Rect2(drawX, drawY, w, h), fill)
	# TSRC frame ring (Draw:6-24): corner on row 0 / ROWS-1 ends, hbar between;
	# vbar edges on the middle rows.
	# without a palette (:6-24 come before pal_swap_set)
	var ts: Texture2D = load(Palette.MENU_TILES)
	if ts != null:
		for i in cnt_draw_rows:
			var horiz := i == 0 or i == ROWS - 1
			for j in CLMS:
				var idx := -1
				if horiz:
					idx = 2 if (j == 0 or j == CLMS - 1) else 0
				elif j == 0 or j == CLMS - 1:
					idx = 1
				if idx < 0:
					continue
				var t: int = FRAME_TSRC[idx]
				draw_texture_rect_region(ts,
					Rect2(drawX + (j << 3), drawY + (i << 3), 8, 8),
					Rect2((t & 15) << 3, (t >> 4) << 3, 8, 8))
	if sub != Sub.OPEN1:                  # Draw:25-28 (contents only when open)
		return
	var xc := drawX + ((CLMS << 3) >> 1)  # Draw:29
	var curs_x := xc - 24                  # Draw:30
	# the two text lines, centred (Draw:32-39)
	var tx := xc - ((TEXT_CONFIRM.length() << 3) >> 1)
	var ty := drawY + 8
	UIFont.draw(self, tx, ty, TEXT_CONFIRM)
	tx = xc - ((TEXT_WARNING.length() << 3) >> 1)
	ty += 8
	UIFont.draw(self, tx, ty, TEXT_WARNING)
	# YES / NO rows + the cursor (Draw:40-45)
	var yx := curs_x + 12
	ty += 12
	UIFont.draw(self, yx, ty, "YES")
	UIFont.draw(self, yx, ty + 8, "NO")
	var cy := ty + ((int(cursor_option == 0) << 3) + 4)   # !cursor_option << 3
	draw_texture(Palette.recolored("res://assets/ui/spr_arrow_6_rgt_0.png", Palette.GUI1),
		Vector2(curs_x, cy - 4))
