class_name TitleScreen
extends Node2D
## GM rmB_Title, behavior-exact where cited (W4 title lane).
##
## Sources (ZALiA-src/scripts): TitleScreen_Create.gml (star table :61-206,
## shooting star :218-233, TITLE :242-249, STORY :253-284, sword :288-292,
## sea sparkle :304-348, camera :433-435), update_TitleScreen.gml (input :4-9,
## music reset :13-21, scroll cadence :27-39, cover :52-53, shooting star
## :59-72), TitleScreen_Draw.gml (draw order + star-surface tiling :17-78,
## story text :113-155, sea sparkle :254-264, sword :268).
##
## The crawl starts over with the body of the default title music: a silent copy of it
## plays along whatever the audio set (Audio_update.gml:5-32, update_TitleScreen.gml:7-21).
## Headless there is no sound clock; frames are counted instead, 60 to a second.

# --- geometry (Create; view (0,0,480x270) at Create time — the update log
# at update_TitleScreen.gml:89-90 confirms x=112, y=46) ---
const HOME_X := 112                 # viewXC(240) - VIEW_W_OG_(128)
const HOME_Y := 46                  # viewYB(270) - VIEW_H_OG(240) + $10
const TITLE_Y_START := HOME_Y + 0x60    # Create:247 (= 142)
const STORY_YOFF := HOME_Y + 0x90       # Create:277 (= 190)
const STORY_W := 0x100              # Create:268
const STORY_H := 0xE0               # Create:269
const SCROLL2_DELAY := 8            # Create:256
const COUNTER_START := -1           # Create:260 (final assignment)
const COUNTER_BOOT := 0x100         # Create:263 — counter starts at 256

# --- shooting star (Create:218-233) ---
const SSTAR_VISIBLE_DELAY := 0x16C  # 364 (final assignment, Create:224)
const SSTAR_BASE := Vector2i(HOME_X + 0x2B, HOME_Y + 3)   # Create:226-227
const SSTAR_MOVE := Vector2i(3, 2)  # Create:229-230
const SSTAR_MAX_MOVES := 0x18       # 24 (Create:232)

# --- room ---
const RM_W := 512
const RM_H := 256
const RM_W_ := 256                  # g.rm_w_ (halves)
# camera (Create:433-435): set_camera_xy(rm_w_-viewW_(), rm_h-viewH()-3)
const CAM_XL := RM_W_ - 240         # 16
const CAM_YT := RM_H - 270 - 3      # -17

# --- MaskWideView: boot pillarbox bars (g_Create.gml:57-60, Surface_Step.
# gml:15-37, Surface_Draw_End.gml:14-18). Armed ONCE per app run (g_Create);
# goto_title_rm.gml:1-5 re-arms only if MaskWideView_RESPAWN (default 0) —
# the post-credits title has no bars. Start press zeroes it
# (update_TitleScreen.gml:3-6).
const MASK_W := 112                 # g_Create:58 (480 - 2*112 = the 256 NES view)
const MASK_SHRINK := 0.25           # Surface_Step:30, per frame
static var mask_armed := true       # g_Create:57 — consumed by the first title

# star-color sequence row 1 (p_init.gml:995-999, BGR -> RGB):
# C_GRY3 / C_BLU4 / C_BLU2 / C_WHT1
const STAR_SEQ := [Color("#747474"), Color("#0000A8"), Color("#3CBCFC"), Color("#FCFCFC")]

# 25 stars (Create:61-206): [x, y, color code 0 W / 1 b / 2 B / 3 G]
const STARS := [
	[0x50, 0x00, 1], [0xA0, 0x00, 2],
	[0x20, 0x08, 3], [0x78, 0x08, 0],
	[0xE0, 0x10, 2],
	[0x10, 0x18, 3], [0x40, 0x18, 0], [0xA0, 0x18, 2], [0xE0, 0x18, 0], [0xE8, 0x18, 1],
	[0x78, 0x20, 2], [0xC8, 0x20, 3], [0xE8, 0x20, 0],
	[0x28, 0x28, 1], [0xD8, 0x28, 2],
	[0x10, 0x30, 3], [0xC8, 0x30, 0],
	[0x18, 0x38, 2], [0xA8, 0x38, 1],
	[0x08, 0x40, 3], [0x48, 0x40, 0],
	[0x80, 0x48, 3], [0xA0, 0x48, 1],
	[0x40, 0x50, 1], [0x60, 0x50, 1],
]

# sea sparkle (Create:304-348): [color code, x off, y off]; base x = 112
# (VIEW_W_WD_ 240 - VIEW_W_OG_ 128) + $10 draw shift, base y = viewYB(270)
# - $50 - 3 = 187 (view (0,0) at Create time, same as HOME_X/Y).
const SPARKLE_BASE := Vector2i(112 + 0x10, 187)
const SPARKLES := [
	[1, 0x93, 0x03], [3, 0x73, 0x06], [1, 0x91, 0x07], [0, 0x8B, 0x09],
	[2, 0xB3, 0x09], [3, 0x8D, 0x0C], [1, 0x5B, 0x13], [2, 0x4B, 0x21],
	[3, 0x4B, 0x24], [0, 0x23, 0x28],
]

# story crawl (TitleScreen_Draw.gml:127-153): 12 lines at 16px pitch,
# PI_BGR4; copyright row PI_BGR1. Text XL = $18 into the story block.
const STORY_LINES := [
	"AFTER GANON WAS DESTROYED,",
	"IMPA TOLD LINK A SLEEPING",
	"SPELL WAS CAST ON PRINCESS",
	"ZELDA. SHE WILL WAKE ONLY",
	"WITH THE POWER OF NO.3",
	"TRIFORCE SEALED IN A PALACE",
	"IN HYRULE. TO BREAK THE",
	"SEAL, CRYSTALS MUST BE",
	"PLACED IN STATUES IN 6",
	"WELL GUARDED PALACES.",
	"LINK SET OUT ON HIS MOST",
	"ADVENTURESOME QUEST YET...",
]

var build_visuals := true            # probes: false = logic only, no scene/tex loads

# --- state (Create + g_Room_Start re-arm) ---
var counter := COUNTER_BOOT          # Create:263
var counter1 := 0                    # g.counter1 (reset by goto_title_rm)
var cycle_num := 0
var title_y := 0
var story_y := 0
var cover_can_draw := true           # Create:358
var sstar_move_num := 0
var start_pressed := false           # Pause press latch -> main enters FILE_SELECT
var mask_state := 0                  # g.MaskWideView: 0 off / 1 wait / 2 shrink
var mask_w := float(MASK_W)          # g.MaskWideView_w

# headless: the lengths of the intro and the body in frames
var intro_frames := 0
var body_frames := 3600              # headless/missing-asset fallback (60 s)
var _music_frames := 0
var _timing: AudioStreamPlayer = null    # Audio.timing_sound_inst
var _timing_body: AudioStream = null
var _timing_prev := -1.0                 # timing_sound_position_prev; < 0 = still the intro

var _fg: Node2D                      # over-terrain drawer (sparkle/sword/cover)
var _logo: Texture2D
var _story_pi4: Array = Palette.GUI1   # PI_BGR4 as W R B, from Title_000 in _ready
var _story_pi1: Array = Palette.GUI1   # PI_BGR1
var _copy_tex: Texture2D             # spr_copyright_char baked through PI_BGR1


func _init() -> void:
	# g_Room_Start _ROOM_B1 re-arm (g_Room_Start.gml:1590-1600 + Create):
	story_y = TITLE_Y_START + STORY_YOFF
	title_y = -(story_y + STORY_H)   # Create:282
	z_index = -1                     # under the terrain layers (GM draws
									 # stars/logo/story before the tiles)
	# boot pillarbox: g_Create arms MaskWideView once per app run
	if TitleScreen.mask_armed:
		mask_state = 1
		TitleScreen.mask_armed = false


func _ready() -> void:
	if not build_visuals:
		return
	_logo = load("res://assets/ui/spr_Title_screen_Title_0.png")
	# terrain: the authored _Title_00 tile file through the normal loader
	# (palette-swapped BG layers; Create:363-425 does the same by hand)
	var scene := SceneLoader.build_scene("Title_000")
	if scene != null:
		add_child(scene)
	# story text palettes from the scene's own table (TitleScreen_Draw.gml:69-99): the
	# letters take the W colour, their shadow the B colour
	var j := SceneLoader.load_json(SceneLoader.scene_json_path("Title_000"))
	if not j.is_empty():
		var table := Palette.scene_table(j)
		if table.size() >= 4:
			_story_pi4 = table[3]
			_story_pi1 = table[0]
	_copy_tex = _bake_wrb("res://assets/ui/spr_copyright_char_0.png",
		{"#FFFFFF": _story_pi1[0], "#0000FF": _story_pi1[2]})
	# over-terrain pass: sea sparkle + sword + black cover
	_fg = Node2D.new()
	_fg.z_index = 90
	_fg.draw.connect(_draw_fg)
	add_child(_fg)
	# sword (16x64 WRB) at (g.rm_w_, rm_h - h/2 - $38 - 4) with PI_MOB_ORG
	# (Create:288-292, Draw:268)
	var sword := Sprite2D.new()
	sword.texture = load("res://assets/ui/spr_Title_screen_Sword_1a_0.png")
	sword.centered = false
	# GM anchor (g.rm_w_, rm_h - 32 - $38 - 4) = (256, 164), but the 16x64
	# sprite's origin is (8,32) [sprites_meta] and draw_sprite_ honors it —
	# true top-left = (248, 132), blade tip bottom-center at (256, 196)
	sword.position = Vector2(RM_W_ - 8, RM_H - 32 - 0x38 - 4 - 32)
	sword.material = Palette.mob_material("ORG")
	sword.z_index = 80
	add_child(sword)
	var intro: AudioStream = load("res://assets/music/mus_Title_Intro_1a.ogg")
	_timing_body = load("res://assets/music/mus_Title_Body_1a.ogg").duplicate()
	_timing_body.loop = true
	intro_frames = roundi(intro.get_length() * 60.0)
	body_frames = roundi(_timing_body.get_length() * 60.0)
	if DisplayServer.get_name() != "headless":
		intro = intro.duplicate()
		intro.loop = false
		_timing = AudioStreamPlayer.new()
		_timing.volume_db = -80.0
		_timing.stream = intro
		add_child(_timing)
		_timing.play()


## _RESET: the first frame of the body, and each time it starts over
func _music_reset() -> bool:
	if _timing == null:
		_music_frames += 1
		return _music_frames >= intro_frames \
			and (_music_frames - intro_frames) % body_frames == 0
	if _timing_prev < 0.0:
		if _timing.playing:
			return false
		_timing.stream = _timing_body
		_timing.play()
		_timing_prev = 0.0
		return true
	var pos := _timing.get_playback_position()
	var again := pos < _timing_prev
	_timing_prev = pos
	return again


## One frame (update_TitleScreen.gml, order-preserved; g's counter1 ticks
## after the screen update — update_game_timers runs later in g_Step).
func tick() -> void:
	# input (:4-6): Start -> FileSelect; kills the pillarbox instantly
	if GameInput.pause_pressed:
		start_pressed = true
		mask_w = 0.0                 # update_TitleScreen:4-5
		mask_state = 0
	var reset := _music_reset()          # :7-21
	if reset:
		cycle_num += 1
		counter = COUNTER_START      # -1
	counter += 1
	var _count := counter >> 8
	# TITLE scroll (:27-39): 1px up every 4th frame
	if (counter & 3) == 0:
		if reset:
			title_y = TITLE_Y_START  # TITLE_Y_RESET
		if _count >= SCROLL2_DELAY or title_y > 0:
			title_y -= 1
	story_y = title_y + STORY_YOFF
	# COVER (:52): black until g.counter1 >= 4
	if counter1 >= 4:
		cover_can_draw = false
	# SHOOTING STAR (:59-72)
	if cycle_num > 1 and counter == SSTAR_VISIBLE_DELAY:
		sstar_move_num = 0
	if _count == 2 and (counter & 3) == 0 and sstar_move_num < SSTAR_MAX_MOVES:
		sstar_move_num += 1
	# MASK (Surface_Step:15-37): wait for the first live logo-scroll frame,
	# then peel both bars off at 0.25px/frame
	if mask_state != 0:
		match mask_state:
			1:
				if (counter & 3) == 0 and title_y > 0:
					mask_state = 2
			2:
				mask_w = maxf(mask_w - MASK_SHRINK, 0.0)
		if mask_w <= 0.0:
			mask_state = 0
	counter1 = (counter1 + 1) & 255
	if build_visuals:
		queue_redraw()
		if _fg != null:
			_fg.queue_redraw()


## Star points with the GM surface-tiling transforms baked in
## (TitleScreen_Draw.gml:46-73): base block at (X1,Y1) 256x128, copied to
## row 1 (two, up-left/up-right), row 2 (right), row 3 (two, x-mirrored),
## plus the y-mirrored left half over the sea. Points outside the room clip
## (the GM surfaces are room-sized).
static func star_points() -> Array:
	var X1 := 128                    # rm_w_ - VIEW_W_OG_ (Draw:19)
	var Y1 := 32                     # rm_h - VIEW_H_OG + $10 (Draw:20-21)
	var W := 256                     # VIEW_W_OG (Draw:46)
	var H := 128                     # VIEW_W_OG_ (Draw:47)
	var x0 := X1 - (W >> 1)          # 0 (Draw:49)
	var x2 := X1 - W                 # -128 (Draw:50)
	var y0 := Y1 - H + 0x20          # -64 (Draw:51)
	var y2 := Y1 + H - 0x08          # 152 (Draw:52)
	var out := []
	for s in STARS:
		var px: int = X1 + s[0] + 3
		var py: int = Y1 + s[1] + 3
		var code: int = s[2]
		var rel_x := px - X1
		var rel_y := py - Y1
		var pts := [
			Vector2i(px, py),                            # base block
			Vector2i(x0 + rel_x, y0 + rel_y),            # row 1 left
			Vector2i(x0 + W + rel_x, y0 + rel_y),        # row 1 right
			Vector2i(X1 + W + rel_x, Y1 + rel_y),        # row 2 right
			Vector2i(x2 - rel_x, y2 + rel_y),            # row 3 (x-mirror)
			Vector2i(x2 + W - rel_x, y2 + rel_y),        # row 3 (x-mirror)
		]
		if rel_x < (W >> 1):                             # sea reflection
			pts.append(Vector2i(x0 + rel_x, Y1 + H - rel_y))
		for p in pts:
			if p.x >= 0 and p.x < RM_W and p.y >= 0 and p.y < RM_H:
				out.append([p, code])
	return out


func _draw() -> void:
	if not build_visuals:
		return
	var phase := (counter1 >> 4) & 3
	# STARRY SKY: surface (phase) = each star at STAR_SEQ[(code+phase)&3]
	for e in star_points():
		draw_rect(Rect2(Vector2(e[0]), Vector2.ONE), STAR_SEQ[(e[1] + phase) & 3])
	# SHOOTING STAR (Draw:87-92)
	if sstar_move_num < SSTAR_MAX_MOVES:
		var sp := SSTAR_BASE + SSTAR_MOVE * sstar_move_num
		draw_rect(Rect2(Vector2(sp), Vector2.ONE), STAR_SEQ[phase])
	# TITLE logo (Draw:101-104) — pre-colored art, no palette
	if _logo != null:
		draw_texture(_logo, Vector2(HOME_X, title_y))
	# STORY crawl (Draw:113-161): text XL $18, 16px pitch, PI_BGR4;
	# (c) row PI_BGR1
	var tx := HOME_X + 0x18
	var ty := story_y
	for line in STORY_LINES:
		UIFont.draw_2slot(self, tx, ty, line, _story_pi4[0], _story_pi4[2])
		ty += 0x10
	if _copy_tex != null:
		draw_texture(_copy_tex, Vector2(HOME_X + 0x18 + (0x7 << 3), ty))
	UIFont.draw_2slot(self, HOME_X + 0x18 + (0x8 << 3), ty, "1987 NINTENDO",
		_story_pi1[0], _story_pi1[2])


## Over-terrain pass: sea sparkle (Draw:254-264) + cover.
func _draw_fg() -> void:
	var idx := counter1 >> 4
	for sp in SPARKLES:
		var c: Color = STAR_SEQ[(sp[0] + idx) & 3]
		_fg.draw_rect(Rect2(Vector2(SPARKLE_BASE.x + sp[1], SPARKLE_BASE.y + sp[2]),
			Vector2.ONE), c)
	if cover_can_draw:
		_fg.draw_rect(Rect2(CAM_XL - 8, CAM_YT - 8, 496, 286), Color("#010101"))
	# pillarbox bars (Surface_Draw_End:14-18): C_BLK1, screen-space at
	# viewXL / viewXR - w, full view height
	if mask_state != 0 and mask_w > 0.0:
		_fg.draw_rect(Rect2(CAM_XL, CAM_YT, mask_w, 270), Color("#010101"))
		_fg.draw_rect(Rect2(CAM_XL + 480 - mask_w, CAM_YT, mask_w, 270),
			Color("#010101"))


static func _bake_wrb(path: String, map: Dictionary) -> Texture2D:
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				var key := "#" + c.to_html(false).to_upper()
				if map.has(key):
					img.set_pixel(x, y, map[key])
	return ImageTexture.create_from_image(img)
