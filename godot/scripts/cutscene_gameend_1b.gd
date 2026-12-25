class_name CutsceneGameEnd1B
extends Node2D
## Cutscene_GameEnd_1B (obj 288) — the ending in `_WestA_3B` (North Castle,
## tile WestA_059, room music `_WakeZelda`): Zelda thanks Link, the curtain
## falls, the kiss, THE END, the credits roll, the Triforce tableau with the
## clear time, then reset to title. Consumes `game_end_state` (its GM init
## even forces it to 1 — entry-order-proof for the Ganon3 quest-2 handoff).
## W8 GameEnd wave; plan = notes/unported_mechanics/W8_GAMEEND_PLAN.md §4.
##
## GM: Cutscene_GameEnd_1B_init.gml (sub-states :9-28, curtain :30-47,
## credits palettes :54-80, DURs :81-88, the credits table :89-307),
## _update.gml (the ladder), _update_1a.gml (the curtain machine),
## _draw.gml (THE END / credits / tableau), Zelda_update_talk_sound.gml
## (the `_FairyFly` type-out warble, aud_play_fairy1.gml).
##
## Geometry (rm_w_ = rm_w >> 1 = 512, g_Room_Start.gml:326): camera left =
## rm_w_ - viewW_() -> the view CENTRES on the room's right-half alcove
## (centre 512). Curtain = viewW()>>3 = 64 columns from CLM (rm_w_>>3)-32 =
## 32 (px 256..768; the port's 480-wide view is fully covered). Zelda at
## (rm_w_+8, y) = centre 520, Link at 504 (update :100-126).

enum Sub { INIT_1A = 1, INIT_2A, DLOG_1A, DLOG_1B, CURT_1A, CURT_1B,
	CURT_2A, CURT_2B, CURT_3A, CURT_3B, OTHR_1A, OTHR_1B, KISS_1A, KISS_1B,
	CRDT_1A, CRDT_1B, TRIF_1A, RPLY_1A, RSET_1A }

const DUR1 := 95                       # Cutscene_init_vars.gml
const CURTAIN_CLMS := 64               # viewW()>>3 (GM 512-wide view)
const CURTAIN_FRAMES := 4
## dl_curtain_tsrc add order (init:35-45): [108, 122, 124, 126, 110] — index
## 0 = the body pair, 1..4 = the tail animation frames (ts_Man_made_7a_WRB,
## tsrc low nibble = atlas col, high nibble = atlas row).
const CURTAIN_TSRC := [108, 122, 124, 126, 110]
const CURTAIN_TEX := "res://assets/tilesets/ts_Man_made_7a_WRB.png"

## Credits (init:81-88): DUR0 192 -> DUR1c 176 hold, DUR2 8 fade step,
## DUR3 7 header beat; CLM1 = (viewXC>>3)-5 = 59, CLM2 = CLM1-4+1 = 56.
const CREDITS_DUR1 := 176
const CREDITS_DUR2 := 8
const CREDITS_DUR3 := 7
const CREDITS_CLM1 := 59
const CREDITS_CLM2 := 56

## GM text palettes are 3-SLOT: each glyph is 2 index colors — the WHITE pixels
## = base slot 0 (W) = BODY, the BLUE pixels = base slot 2 (B) = DROP-SHADOW
## (base order "WRBGYMKC"; red/slot 1 is unused by the font). The credits write a
## 3-colour string at get_pal_pos(PI) via change_pal(strReplaceAt(...,PAL#))
## (GameEnd_1B_update:306-407) so BOTH slots ladder. UIFont.draw_2slot renders
## body + shadow; W8 shipped only the body colour (shadow dropped). init:55-79,
## p_init.gml BGR ints -> RGB. BODY ladders (== the W8 single colours):
const TITL_LADDER := [Color("#A80010"), Color("#E40058"), Color("#FC74B4"), Color("#FCFCFC")]  # PNK4/PNK3/PNK2/WHT1
const NAME_LADDER := [Color("#0000A8"), Color("#2038EC"), Color("#5C94FC"), Color("#FCFCFC")]  # BLU4/VLT3/VLT2/WHT1
## SHADOW ladders (slot 2, same step index): TITL PAL1-4 blue = PNK4,PNK4,PNK4,
## PNK3; NAME PAL1-4 blue = BLU4,BLU4,BLU4,VLT3 (init:70-79).
const TITL_SHADOW := [Color("#A80010"), Color("#A80010"), Color("#A80010"), Color("#E40058")]  # PNK4/PNK4/PNK4/PNK3
const NAME_SHADOW := [Color("#0000A8"), Color("#0000A8"), Color("#0000A8"), Color("#2038EC")]  # BLU4/BLU4/BLU4/VLT3
const STAF_COLOR := Color("#FCFCFC")      # STAF_PAL1 slot0 = WHT1 (CREDITS_STAF_PI=PI_MOB_BLU)
const STAF_SHADOW := Color("#747474")     # STAF_PAL1 slot2 = GRY3 (init:67)
const THE_END_COLOR := Color("#FCFCFC")   # THE_END_PI = PI_GUI1 slot0 = WHT1 (init:52)
## default PI_GUI1 = build_pal(WHT1,RED3,VLT3) (p_init:747) slot2 = VLT3 -> the
## shadow for THE END and the clear-time label (also NAME_PAL4's slot2 when the
## label draws, so identical either way).
const GUI_SHADOW := Color("#2038EC")      # VLT3

## The authored credits table (init:89-307, VERBATIM incl. "PROGRAMER"):
## [title(col0), name1..name4(col1-4), group(col5), centred(col6)].
## CREDITS_COUNT1 = 24 (the zero row + 23 entries).
const CREDITS := [
	["", "", "", "", "", "", 0],
	["", "HOVERBAT", "", "", "", "LINK IS ADVENTURESOME CREATOR", 0],
	["", "GAMEMAKER STUDIO", "TILED MAP EDITOR", "", "", "MADE WITH", 1],
	["", "PALETTE SWAPPER BY PIXELATED POPE", "GMSCHED BY SKYFLOOGLE", "", "", "MADE WITH", 1],
	["", "BROOMIETUNES", "ISABELLE CHIMING (VRC6 OST)", "", "", "ADDITIONAL MUSIC AND SOUND", 1],
	["", "NIKOS8BITSTEREO (NIKOTENGOKU)", "Nomaph", "", "", "ADDITIONAL MUSIC AND SOUND", 1],
	["", "WYNG (ORCHESTRAL SOUNDTRACK)", "KOJI KONDO (ZELDA 1 AUDIO)", "", "", "ADDITIONAL MUSIC AND SOUND", 1],
	["", "WOLFZEN 'XIB' SKIIGH", "CAPTAIN BOZO", "GUARDIAN", "BLACKMAGE14", "PATRONS", 1],
	["", "X570 BELMONT", "TECHTONIC IMPROV", "ROBIN AM", "KOEBI", "PATRONS", 1],
	["", "FLUFFY TAIL", "REINEKE", "JERBERJER", "DRALKKIN", "PATRONS", 1],
	["", "JACOB THE MOO", "ATOMIC DRACULA", "AARON", "ZABII", "PATRONS", 1],
	["", "MOM", "DAD", "PATRICK", "ERIN", "SPECIAL THANKS", 1],
	["", "VINNY", "SCHMIDTTYGAMES", "TRAILZ", "ALTERNA4091", "SPECIAL THANKS", 1],
	["", "SOPHILAUTIA", "BROOMIETUNES", "ANARKHYA", "Nomaph", "SPECIAL THANKS", 1],
	["", "LINK IS ADVENTURESOME COMMUNITY", "AND ANYONE ELSE THAT I MISSED!", "", "", "SPECIAL THANKS", 1],
	["EXECUTIVE PRODUCER", "HIROSHI YAMAUCHI", "", "", "", "ORIGINAL GAME STAFF", 0],
	["PRODUCER", "SHIGERU MIYAMOTO", "", "", "", "ORIGINAL GAME STAFF", 0],
	["DIRECTOR", "TADASHI SUGIYAMA", "YASUHISA YAMAMURA", "", "", "ORIGINAL GAME STAFF", 0],
	["DESIGNER", "KAZUNOBU SHIMIZU", "", "", "", "ORIGINAL GAME STAFF", 0],
	["SOUND COMPOSER", "AKITO NAKATSUKA", "", "", "", "ORIGINAL GAME STAFF", 0],
	["PROGRAMER", "KAZUAKI MORITA", "TATSUO NISHIYAMA", "", "", "ORIGINAL GAME STAFF", 0],
	["PROGRAMER", "SHIGEHIRO KASAMATSU", "YASUNARI NISHIDA", "", "", "ORIGINAL GAME STAFF", 0],
	["PROGRAMER", "TOSHIHIKO NAKAGO", "", "", "", "ORIGINAL GAME STAFF", 0],
	["THANKS A MILLION!", "START  - 2ND QUEST", "SELECT - DO NOT SAVE", "", "", "ORIGINAL GAME STAFF", 0],
]
const CREDITS_COUNT1 := 24

var mn: Node = null
var player: Player = null
var finished := false                  # latched after goto_title (the room
                                       # teardown frees this node in-game)
var sub_state: int = 0                 # g.cutscene_part (0 -> INIT_1A)
var timer := 0                         # g.cutscene_timer
var counter := 0                       # g.counter1
var rm_w_half := 512                   # g.rm_w_ (WestA_059 = 1024 px wide)
var ground_y := 0                      # GROUND_Y (INIT_1A scan)
var ceil_y := 0                        # CEILNG_Y
var can_draw_l_and_z := false
var the_end := false                   # THE_END_can_draw
var tableau := false                   # triforce_can_draw
var zelda: ZeldaNPC = null
var _dlg: DialogueBox = null

# curtain grid (dg_curtain 64 x [pillar, done, cur_row, top_row, ground_row]
# + port flags: 'touched' for the draw model, 'frozen' for the CURT_3A trim —
# GM zeroes the pillar flag but its PAINTED tiles persist on the layer (the
# fallen side drapes framing the credits); the port draws state, so trimmed
# columns freeze instead of vanishing)
var c_pillar: Array = []
var c_done: Array = []
var c_cur: Array = []
var c_top: Array = []
var c_ground: Array = []
var c_touch: Array = []
var c_frozen: Array = []
var curtain_frame := CURTAIN_FRAMES    # init:47
var curtain_lowest := 0                # curtain_lowest_row
var curtain_clm := 32                  # CURTAIN_CLM = (rm_w_>>3) - 32

# credits machine (dg_CREDITS row 0 cells)
var c_idx := 0                         # [0] current credit
var c_step := 0                        # [1]
var c_dur := 0                         # [2]
var c_hdr := 0                         # [3] header counter (parity = visible)
var c_title_on := 0                    # [4]
var c_names_on := 0                    # [5]
var t_col: Color = TITL_LADDER[0]     # title BODY (slot 0); shadow derived at draw
var n_col: Color = NAME_LADDER[0]     # names BODY (slot 0); shadow derived at draw

static var _curtain_tex: Texture2D
var _pc_layer: CanvasItem = null
var _curtain_layer: CanvasItem = null
var _text_layer: CanvasItem = null
var _tri_layer: CanvasItem = null


func setup(main_node: Node) -> void:
	mn = main_node
	player = mn.player
	CutsceneShadowBoss2._load_static()
	if _curtain_tex == null and ResourceLoader.exists(CURTAIN_TEX):
		_curtain_tex = load(CURTAIN_TEX)
	mn.game_end_state = 1              # init:29 (the 1B room IS the ending)
	mn.cutscene_active = true
	if mn._hud != null:
		mn._hud.visible = false        # with (HUD) instance_destroy() (init:5-8)
	if player != null:
		player.pc_lock = true          # receiver seam: locked from frame 1
		player.visible = false         # L&Z drawn by the cutscene (tail :576-600)
	rm_w_half = 512
	if mn.current != null:
		rm_w_half = int(mn.current.get_meta("map_size_px", Vector2i(1024, 512)).x) >> 1
	curtain_clm = (rm_w_half >> 3) - (CURTAIN_CLMS >> 1)
	_pc_layer = _layer(50, _draw_pc)
	_curtain_layer = _layer(90, _draw_curtain)
	_text_layer = _layer(92, _draw_text)
	_tri_layer = _layer(92, _draw_tri)
	# Zelda spawns AFTER this node in the same populate pass — bind lazily.


func _bind() -> void:
	if not is_inside_tree():
		return                         # probe drive: refs injected directly
	if zelda == null:
		for z in get_tree().get_nodes_in_group("zelda"):
			zelda = z
	if zelda != null:
		zelda.z_index = 51             # Zelda in front of Link (tail :595-599)
	if _dlg == null:
		for d in get_tree().get_nodes_in_group("dialogue_ui"):
			if d is DialogueBox:
				_dlg = d


func _layer(z: int, cb: Callable) -> CanvasItem:
	var l := CutsceneShadowBoss2.Layer.new()
	l.z_index = z
	l.cb = cb
	add_child(l)
	return l


func _solid_at(px: int, py: int) -> int:
	if mn == null or mn.world == null:
		return 0
	return mn.world.solid_at(px, py)


func _ground_row(px: int, from_row: int) -> int:
	var r := from_row
	var rows: int = mn.world.h if (mn != null and mn.world != null) else 64
	while r < rows and _solid_at(px, r << 3) == 0:
		r += 1
	return r


func _ceil_row(px: int, from_row: int) -> int:
	var r := from_row
	while r > 0 and _solid_at(px, r << 3) == 0:
		r -= 1
	return r


func tick(_player: Player) -> void:
	if mn == null or player == null or finished:
		return
	_bind()
	counter = GameObj.gcounter1
	if timer > 0:
		timer -= 1
	mn.cutscene_active = true          # g.cutscene = 1 (:1)
	mn.cutscene_cam_x = float(rm_w_half)   # set_camera_xy(rm_w_-viewW_) (:34)
	player.pc_lock = true              # g.pc_lock = 16777215 (:6)
	the_end = false                    # re-asserted by the states (:7-8)
	tableau = false
	_reposition_dialogue()             # (:9-19)
	if sub_state == 0:
		sub_state = Sub.INIT_1A        # (:20-23)

	match sub_state:
		Sub.INIT_1A:
			if timer > 0:
				return
			# GROUND/CEILNG at the view centre from the PC arrival row (:35-38)
			var gr := _ground_row(rm_w_half, maxi(0, player.yt >> 3))
			ground_y = gr << 3
			ceil_y = (_ceil_row(rm_w_half, gr - 4) + 1) << 3
			_init_curtain()
			timer = 0
			sub_state = Sub.INIT_2A
		Sub.INIT_2A:
			if timer > 0:
				return
			# (:100-126) place the couple at the alcove
			can_draw_l_and_z = true
			if zelda != null:
				var zcy := zelda.yt + (ZeldaNPC.HH >> 1)
				zelda.x_scale = -1
				zelda.set_center(rm_w_half + 8, zcy)       # (520, y)
				zelda.sub_state = ZeldaNPC.Sub.TALK1
				player.xl = (rm_w_half + 8 - 16) - (Player.WW >> 1)   # centre 504
				player.yt = zelda.yt
				if player.is_cucco:                # (:114-119) set_xy(Zelda.x - 11, Zelda.y - 3)
					player.xl = rm_w_half + 8 - 11 - (Player.WW >> 1)
					player.yt = zcy - 3 - (player.hh() >> 1)
				player.position = Vector2(player.xl, player.yt)
				player.x_scale = 1
			timer = DUR1
			sub_state = Sub.DLOG_1A
		Sub.DLOG_1A:
			if timer > 0:
				return
			# (:127-145) Zelda speaks 0Z_00_ ver A, skip NONE
			if _dlg != null:
				# dialogue_source = Zelda ver 1 (_WestA_3B row) -> dm_dialogue "Zelda01_Type"
				# = TYPE_ZLDA1 (DialogueWindow_Create.gml:69; update_Dialogue.gml:16-29)
				_dlg.open_text(_zelda_line(), "NONE", DialogueBox.ZLDA1)
			if zelda != null:
				zelda.sub_state = ZeldaNPC.Sub.TALK1
			timer = 4
			sub_state = Sub.DLOG_1B
		Sub.DLOG_1B:
			if timer > 0:
				return
			# (:146-161) wait for the type-out; _FairyFly warble while writing
			# (Zelda_update_talk_sound.gml -> aud_play_fairy1.gml)
			if _dlg != null and not _dlg.is_fully_shown():
				GameAudio.keepalive("_FairyFly", self)
				return
			timer = DUR1
			sub_state = Sub.CURT_1B
		Sub.CURT_1B:
			if timer > 0:
				return
			if not _curtain_step(3, 1, 2):    # falls to 2 rows above ground
				return
			timer = DUR1
			sub_state = Sub.KISS_1A
		Sub.KISS_1A:
			if timer > 0:
				return
			# (:174-191) they step 4px together behind the curtain
			player.xl += 4 * player.x_scale
			player.position = Vector2(player.xl, player.yt)
			if zelda != null:
				zelda.place_px(zelda.xl + 4 * zelda.x_scale, zelda.yt)
				zelda.sub_state = ZeldaNPC.Sub.KISS
			timer = DUR1
			sub_state = Sub.OTHR_1A
		Sub.OTHR_1A:
			if timer > 0:
				return
			timer = 0
			sub_state = Sub.OTHR_1B
		Sub.OTHR_1B:
			the_end = true
			if timer > 0:
				return
			# (:200-232) credits music: the Default-set `_Credits` (sound 36 =
			# mus_End_Credits_1a, Audio_Create.gml:2502-2504) has no intro ->
			# _will_loop defaults TRUE -> loops as the room body.
			mn.stop_music()
			mn._play_music("_Credits")
			timer = DUR1
			sub_state = Sub.CURT_2A
		Sub.CURT_2A:
			the_end = true
			if timer > 0:
				return
			sub_state = Sub.CURT_2B
		Sub.CURT_2B:
			the_end = true
			if not _curtain_step(3, 1, 0):    # to the floor
				return
			if _dlg != null:
				_dlg.close()                   # menu_state = CLOS1 (:252)
				_dlg.position = Vector2.ZERO
			can_draw_l_and_z = false           # (:253)
			timer = DUR1
			sub_state = Sub.CURT_3A
		Sub.CURT_3A:
			if timer > 0:
				return
			_trim_curtain()                    # (:257-287)
			sub_state = Sub.CURT_3B
		Sub.CURT_3B:
			if not _curtain_step(3, -1, 4):    # rises, leaves the pelmet
				return
			timer = DUR1 + 2                   # (:297-298)
			sub_state = Sub.CRDT_1A
		Sub.CRDT_1A:
			if timer > 0:
				return
			# (:301-312) arm the machine on credit 1
			c_idx = 1
			c_step = 0
			c_dur = CREDITS_DUR3
			c_hdr = 1
			c_title_on = 0
			c_names_on = 0
			sub_state = Sub.CRDT_1B
		Sub.CRDT_1B:
			_credits_machine()
		Sub.TRIF_1A:
			if timer > 0:
				return
			tableau = true
			timer = 8
			sub_state = Sub.RPLY_1A
		Sub.RPLY_1A:
			tableau = true
			if timer > 0:
				return
			# (:429-565) START = 2ND QUEST (the quest-2 New Game+ rollover on
			# this slot, GameEnd_1B:442-476 — task #198), SELECT = DO NOT SAVE
			# (:436-441 common arm only). Both land at the title (:562-573).
			if GameInput.pause_pressed or GameInput.magic_pressed:
				mn.stop_music()
				mn.quest_timer_state = 0       # QuestTimer_state = 0 (:440)
				if GameInput.pause_pressed:    # Pause_pressed arm (:442)
					if not SaveGame.quest2_rollover():
						return                 # not written: START again, or SELECT
				timer = DUR1
				sub_state = Sub.RSET_1A
		Sub.RSET_1A:
			# (:566-574) black-out, then title
			RenderingServer.set_default_clear_color(Color("#010101"))
			if timer > 0:
				return
			player.visible = true
			player.pc_lock = false
			finished = true
			mn.goto_title()                    # goto_title_rm()
			return
	_refresh_layers()


## GM :9-19 — while the box is up it floats just above the couple, centred.
func _reposition_dialogue() -> void:
	if _dlg == null or not DialogueBox.is_open:
		return
	var view_left := rm_w_half - 240           # port view 480; centre = rm_w_
	var target_x := ((rm_w_half - ((DialogueBox.CLMS >> 1) << 3)) >> 3) << 3
	var target_y := ((player.yt - (DialogueBox.ROWS << 3) - 8) >> 3) << 3
	# the box is screen-space: its world y is taken relative to viewYT()
	# (GmView.yt, update_Dialogue.gml:96-97 drawY = viewYT + Y_BASE)
	var cam_top := GmView.yt
	var def_x := (((view_left + 240) - 8) >> 4) << 4
	_dlg.position = Vector2(float(target_x - def_x),
		float((target_y - cam_top) - DialogueBox.Y_BASE))


func _zelda_line() -> String:
	var f := ModFiles.open("res://data/dialogue.json")
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary and d.has("0Z_00_"):
			return str(d["0Z_00_"].get("A", ""))
	return "YOU SAVED<HYRULE AND<YOU ARE A<REAL HERO!"


## ---- curtain (init:30-47 + INIT_1A :39-99 + _update_1a.gml) ----------------

func _init_curtain() -> void:
	c_pillar.clear(); c_done.clear(); c_cur.clear()
	c_top.clear(); c_ground.clear(); c_touch.clear(); c_frozen.clear()
	curtain_lowest = 0
	curtain_frame = CURTAIN_FRAMES
	var layer := _find_curtain_layer()
	for i in CURTAIN_CLMS:
		var cx := curtain_clm + i
		var px := cx << 3
		var gr := _ground_row(px, maxi(0, (player.yt >> 3)))
		var top := _ceil_row(px, gr - 4) + 1          # dl3 (find_row_solid + 1)
		var cur := top + 4                            # dl2 (the start row)
		c_ground.append(gr)
		c_top.append(top)
		c_cur.append(cur)
		c_done.append(false)
		c_touch.append(false)
		c_frozen.append(false)
		if curtain_lowest < cur:
			curtain_lowest = cur
		# pillar presence from the authored CURTAINS art at (start - 2)
		var flag := 0
		if layer != null:
			var ac: Vector2i = layer.get_cell_atlas_coords(Vector2i(cx, cur - 2))
			if ac.x >= 0:
				flag = 1 + (ac.x & 1)                 # 1 + (tsrc & 1)
		c_pillar.append(flag)
	if layer != null and _curtain_layer != null:
		_curtain_layer.material = layer.material      # room palette parity


func _find_curtain_layer() -> TileMapLayer:
	if mn == null or mn.current == null:
		return null
	for ch in mn.current.get_children():
		if ch is TileMapLayer and "CURTAIN" in str(ch.name).to_upper():
			return ch
	return null


## Cutscene_GameEnd_1B_update_1a.gml, verbatim counters. Steps once per
## (1 << timing_pow) frames; returns true when every pillar pair completed.
func _curtain_step(timing_pow: int, dir: int, end_pad: int) -> bool:
	if (counter & ((1 << timing_pow) - 1)) != 0:
		return false
	curtain_frame += dir
	if curtain_frame == 0:
		curtain_frame = CURTAIN_FRAMES
	elif curtain_frame > CURTAIN_FRAMES:
		curtain_frame = 1
	# GM ±1-truthiness: _C1 = (dir>0 && frame==1) || (dir<0 && frame==FRAMES)
	var c1: bool = (dir > 0 and curtain_frame == 1) \
		or (dir < 0 and curtain_frame == CURTAIN_FRAMES)
	var complete := true
	for i in range((CURTAIN_CLMS >> 1) - 1, -1, -1):
		var idx := i << 1
		if c_pillar[idx] == 0 or c_frozen[idx] or c_done[idx]:
			continue
		if dir < 0 and c_cur[idx] < curtain_lowest:
			continue                       # rising: bottom rows first
		if dir > 0 and curtain_frame == 1 and c_cur[idx] >= c_ground[idx]:
			c_done[idx] = true
			c_done[idx + 1] = true
		else:
			c_touch[idx] = true
			if c1:
				c_cur[idx] += dir          # the body row advances
				c_cur[idx + 1] += dir
			if curtain_frame == CURTAIN_FRAMES:
				var y: int = c_cur[idx]
				if dir > 0:
					if y >= c_ground[idx] or y >= ((ground_y >> 3) - end_pad):
						c_done[idx] = true
						c_done[idx + 1] = true
						continue
				else:
					if y <= (c_top[idx] + 4) or y <= ((ceil_y >> 3) + end_pad):
						c_done[idx] = true
						c_done[idx + 1] = true
						continue
			complete = false
	if complete:
		for i in CURTAIN_CLMS:
			c_done[i] = false              # reset for the next phase
	if c1:
		curtain_lowest = 0
		for i in range((CURTAIN_CLMS >> 1) - 1, -1, -1):
			var idx := i << 1
			if c_pillar[idx] != 0 and not c_frozen[idx] and not c_done[idx]:
				if curtain_lowest < c_cur[idx]:
					curtain_lowest = c_cur[idx]
	return complete


## CURT_3A (:257-287): keep only the contiguous centre span of pillars; the
## outer columns freeze fully fallen (their GM tiles persist as side drapes).
func _trim_curtain() -> void:
	var half := CURTAIN_CLMS >> 1
	for pass_dir: int in [1, -1]:
		var found := false
		var start := half if pass_dir > 0 else half - 1
		for j in half:
			var idx: int = start + j * pass_dir
			if idx < 0 or idx >= CURTAIN_CLMS:
				break
			if found:
				c_frozen[idx] = true
			elif c_pillar[idx] == 0:
				found = true


## ---- credits machine (CRDT_1B :313-418) ------------------------------------

func _credits_machine() -> void:
	if c_dur > 0:
		c_dur -= 1
		if c_dur == 0:
			# header re-show on the new credit's first beat (:323-326)
			if c_hdr != 0 and (c_hdr & 1) == 0 and c_step == 0:
				c_hdr += 1
			c_step += 1
			match c_step:
				1:
					c_title_on = 1
					t_col = TITL_LADDER[0]
					c_dur = CREDITS_DUR2
				2:
					t_col = TITL_LADDER[1]
					c_dur = CREDITS_DUR2
				3:
					t_col = TITL_LADDER[2]
					c_dur = CREDITS_DUR2
				4:
					t_col = TITL_LADDER[3]
					c_dur = CREDITS_DUR1
				5:
					c_names_on = 1
					n_col = NAME_LADDER[0]
					c_dur = CREDITS_DUR2
				6:
					n_col = NAME_LADDER[1]
					c_dur = CREDITS_DUR2
				7:
					n_col = NAME_LADDER[2]
					c_dur = CREDITS_DUR2
				8:
					n_col = NAME_LADDER[3]
					c_dur = CREDITS_DUR1
					if c_idx == CREDITS_COUNT1 - 2:
						c_hdr = 0            # hide the header before the card
					if c_idx == CREDITS_COUNT1 - 1:
						c_idx = CREDITS_COUNT1   # natural end
				9:
					t_col = TITL_LADDER[2]
					n_col = NAME_LADDER[2]
					c_dur = CREDITS_DUR2
				10:
					t_col = TITL_LADDER[1]
					n_col = NAME_LADDER[1]
					c_dur = CREDITS_DUR2
					# header off at a group boundary (:381-384)
					if c_idx + 1 < CREDITS_COUNT1 \
							and str(CREDITS[c_idx][5]) != str(CREDITS[c_idx + 1][5]):
						c_hdr += 1
				11:
					t_col = TITL_LADDER[0]
					n_col = NAME_LADDER[0]
					c_dur = CREDITS_DUR2
				12:
					c_idx += 1
					c_step = 0
					c_dur = CREDITS_DUR3
					c_title_on = 0
					c_names_on = 0
	# skip: Pause once past the first credit or already fading (:401-407)
	var skip := false
	if GameInput.pause_pressed and (c_idx > 1 or c_step >= 9):
		skip = true
		t_col = TITL_LADDER[3]
		n_col = NAME_LADDER[3]
	if c_idx >= CREDITS_COUNT1 or skip:
		# (:408-417) park on the THANKS card -> tableau
		c_step = 0
		c_hdr = 0
		c_title_on = 1
		c_names_on = 1
		c_idx = CREDITS_COUNT1 - 1
		t_col = TITL_LADDER[3]
		n_col = NAME_LADDER[3]
		timer = 32
		sub_state = Sub.TRIF_1A


## ---- drawing ----------------------------------------------------------------

func _refresh_layers() -> void:
	if zelda != null and is_instance_valid(zelda):
		zelda.visible = can_draw_l_and_z
		if can_draw_l_and_z:
			zelda.x_scale = -player.x_scale   # tail :595 (xScale = -pc.xScale)
	if _pc_layer != null:
		_pc_layer.material = player.material
		_pc_layer.queue_redraw()
	if _tri_layer != null:
		_tri_layer.material = CutsceneShadowBoss2.tri_mat(counter)
		_tri_layer.queue_redraw()
	if _curtain_layer != null:
		_curtain_layer.queue_redraw()
	if _text_layer != null:
		_text_layer.queue_redraw()


## the PC in POSE1 (skin col 15, PC_init.gml:65) while can_draw (tail :576-586)
func _draw_pc(ci: CanvasItem) -> void:
	if not can_draw_l_and_z or player == null:
		return
	CutsceneShadowBoss2.draw_pc(ci, player, 15)


func _draw_curtain(ci: CanvasItem) -> void:
	if _curtain_tex == null or c_pillar.is_empty():
		return
	for i in range(0, CURTAIN_CLMS, 2):
		if c_pillar[i] == 0 or not c_touch[i]:
			continue
		var px := (curtain_clm + i) << 3
		# body rows: (top+4-1) .. (cur-2); the animated tail at (cur-1)
		var first: int = c_top[i] + 3
		for r in range(first, c_cur[i] - 1):
			_blit_pair(ci, px, r << 3, CURTAIN_TSRC[0])
		_blit_pair(ci, px, (c_cur[i] - 1) << 3, CURTAIN_TSRC[curtain_frame])


func _blit_pair(ci: CanvasItem, px: int, py: int, tsrc: int) -> void:
	var col := tsrc & 15
	var row := (tsrc >> 4) & 15
	ci.draw_texture_rect_region(_curtain_tex, Rect2(px, py, 8, 8),
		Rect2(col * 8, row * 8, 8, 8))
	ci.draw_texture_rect_region(_curtain_tex, Rect2(px + 8, py, 8, 8),
		Rect2((col + 1) * 8, row * 8, 8, 8))


func _draw_text(ci: CanvasItem) -> void:
	# THE END (draw.gml:22-33): X1 = rm_w_-44, X2 = rm_w_+18, Y = GROUND_Y-13.
	# THE_END_PI = PI_GUI1 default -> white body / VLT3 shadow (GUI_SHADOW).
	if the_end:
		var ey := float(ground_y - 16 + 3)
		UIFont.draw_2slot(ci, float(rm_w_half - 32 - 12), ey, "THE", THE_END_COLOR, GUI_SHADOW)
		UIFont.draw_2slot(ci, float((rm_w_half + 32) - 12 - 2), ey, "END", THE_END_COLOR, GUI_SHADOW)
	# credits (draw.gml:34-97). Shadow (slot 2) is the ladder's parallel entry;
	# each body colour is unique in its ladder, so find() recovers the step.
	if c_idx > 0 and c_idx < CREDITS_COUNT1:
		var last := c_idx == CREDITS_COUNT1 - 1
		var row: Array = CREDITS[c_idx]
		var t_shad: Color = TITL_SHADOW[maxi(0, TITL_LADDER.find(t_col))]
		var n_shad: Color = NAME_SHADOW[maxi(0, NAME_LADDER.find(n_col))]
		var y := float(ground_y - 148) if last else float(ground_y - 138)
		if (c_hdr & 1) == 1:
			var htext := str(row[5])
			UIFont.draw_2slot(ci, float(rm_w_half) - float((htext.length() << 3) >> 1),
				y, htext, STAF_COLOR, STAF_SHADOW)
		if c_title_on == 1 and str(row[0]) != "":
			y += 32.0 if last else 24.0
			UIFont.draw_2slot(ci, float(CREDITS_CLM2 << 3), y, str(row[0]), t_col, t_shad)
		if c_names_on == 1:
			var x0 := float((CREDITS_CLM1 << 3) - 40 + 32) if last \
				else float((CREDITS_CLM1 << 3) - 20)
			for k in range(1, 5):
				var txt := str(row[k])
				if txt == "":
					break
				var x := x0
				if int(row[6]) == 1:
					x = float(rm_w_half) - float((txt.length() << 3) >> 1)
				y += 16.0
				UIFont.draw_2slot(ci, x, y, txt, n_col, n_shad)
	# the clear-time block rides the tableau (draw.gml:99-111). Label = default
	# PI_GUI1 (white/VLT3); value = CREDITS_STAF_PI (white/GRY3).
	if tableau:
		var t1 := "-CLEAR QUEST TIME-"
		UIFont.draw_2slot(ci, float(rm_w_half) - float((t1.length() << 3) >> 1),
			float(ground_y - 48), t1, Color("#FCFCFC"), GUI_SHADOW)
		var t2: String = mn.quest_time_text()
		UIFont.draw_2slot(ci, float(rm_w_half) - float((t2.length() << 3) >> 1),
			float(ground_y - 48 + 8 + 4), t2, STAF_COLOR, STAF_SHADOW)


func _draw_tri(ci: CanvasItem) -> void:
	if not tableau or CutsceneShadowBoss2._tri_tex == null:
		return
	# draw.gml:1-21: 3 sprites around (viewXC-16, GROUND_Y-132), middle -16
	var base_y := ground_y - 112 - 20
	var x := rm_w_half - 16
	for i in 3:
		x += 8
		var y := base_y - 16 if i == 1 else base_y
		ci.draw_texture(CutsceneShadowBoss2._tri_tex, Vector2(x - 8, y - 8))
