class_name PauseMenu
extends Control
## GM obj PauseMenu: the pause window with its SPELL, ITEM and MAP pages.
##
## PauseMenu_update.gml is one step a frame, `menu_state`:
##   1 set up (+_OpenGUI) -> 2 -> 3 enemy palettes of the menu -> 4 the window grows
##   or shrinks one section a frame, `built_count` up to 11, 21 with the map
##   (PauseMenu_update_1a) -> 5 input (PauseMenu_update_2a) -> 6 closing: a window
##   wider than 11 goes back to the page before the map -> 7 one section less a
##   frame -> 8 closed.
## PauseMenu_udp.gml fixes what the frame shows (_udp); PauseMenu_Draw.gml draws it.
## Everything is drawn relative to Window_xl0 = get_menu_x() and drawY = viewYT() + 46.

enum Tab { NONE, SPELL, ITEM, MAP }   # GM state low nibble (SPELL=1 default)

const WINDOW_CLMS := 14        # GUI_WIN_CLMS1 (g_Create:1116)
const WINDOW_ROWS := 23        # Window_ROWS_DEF (PauseMenu_Create:22)
const ANIM_FRAMES_DEF := 11    # PauseMenu_Create:23,41 (23 >> 1)
const ANIM_FRAMES_MAP := 21    # 11 + (MapWindow_CLMS 34 − 14) >> 1 (Create:42)
const MAP_CLMS := 34
const Y_BASE := 46             # Menu_Create.gml:3
const WINDOW_W0 := WINDOW_CLMS * 8
const DUR_ARROW_BLINK := 6     # PauseMenu_Create.gml:20
## dl_map_anim_data (PauseMenu_Create.gml): the map paper's columns as it unrolls
const MAP_ANIM := [0, 2, 6, 11, 16, 20, 24, 27, 30, 32, 32]

var menu_state := 0            # 0 closed; 1..8 = the GM ladder
var _mob_on_open := {}         # rm_pal_on_open: the room's enemy palettes under the menu
var tab: int = Tab.SPELL
var tab_prev: int = Tab.NONE   # GM parks the previous tab in the high nibble
var built_count := 0
var _player: Player = null
var state_dir := 0             # +-6 after a page change: that side's letter blinks out
var _timer := 0                # a page change from or to the map waits 2 frames
var _delayed := []             # mapDelay1_*: tab, tab_prev, state_dir
var map_clm_off := 0           # the palace map's scroll
var map_row_off := 0
# what PauseMenu_udp fixed for this frame
var _u_built := 0              # canDrawSections; 0 draws nothing
var _u_state := 0
var _u_tab := 0
var _u_prev := 0
var _u_dir := 0
var _u_off := Vector2i.ZERO

# g.dl_Spell_STR (g_Create.gml:1848-1866), bit 1 << index; the page shows
# get_spell_cost >> 1.
const SPELL_NAMES := ["PROTECT", "JUMP", "HEAL", "FAIRY", "FIRE", "REFLECT",
	"ENIGMA", "THUNDER", "SUMMON"]
const SPELL_COUNT := 9
## GM g.spell_selected — the menu cursor, persists across opens. While on a
## learned spell it QUEUES it (PauseMenu_update_2a:44-47: spell_ready =
## spell_selected); casting later clears the queue, not the cursor.
static var spell_selected := 1

# --- R6b hold views (Surface_Step:76-90 + Surface_Draw_End:52-59) ---
var _hold_hints := false       # can_draw_hints
var _hold_keys := false        # can_draw_keys


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	hide()


func open(player: Player) -> void:
	_player = player
	menu_state = 1
	tab = Tab.SPELL                 # update_menus.gml:21
	tab_prev = Tab.NONE
	show()


func is_open() -> bool:
	return menu_state != 0


## Closed at once, without the steps of tick().
func drop() -> void:
	if menu_state > 3:
		Palette.set_room_mob(_mob_on_open)
	menu_state = 0
	built_count = 0
	_u_built = 0
	_player = null
	hide()


## One PauseMenu_update. True on the frame the menu is closed.
func tick() -> bool:
	_u_built = 0
	state_dir -= signi(state_dir)
	MenuDirector.hide_objects(self, _player)
	match menu_state:
		1:
			_udp()
			Svc.audio.play("_OpenGUI")
			menu_state = 2
		2:
			menu_state = 3
		3:
			_mob_on_open = Palette.room_mob.duplicate(true)      # PauseMenu_update.gml:96-97
			Palette.change_room_mob("ORG", Palette.MOB_ORG1)
			Palette.change_room_mob("RED", Palette.MOB_RED2)
			menu_state = 4
		4:
			if tab == Tab.SPELL:
				_pick_known_spell()
			elif tab == Tab.MAP and Player.current_dungeon > 0:
				_centre_dungeon_map()
			var tgt := ANIM_FRAMES_MAP if tab == Tab.MAP else ANIM_FRAMES_DEF
			built_count += signi(tgt - built_count)
			_udp()
			if built_count == tgt:
				menu_state = 5
		5:
			_update_2a()
		6:
			if built_count > ANIM_FRAMES_DEF or tab == Tab.MAP:
				var t := tab
				tab = tab_prev
				tab_prev = t
				built_count -= 1
			_udp()
			menu_state = 7
		7:
			built_count -= 1
			if built_count < 0:
				Palette.set_room_mob(_mob_on_open)
				menu_state = 8
			else:
				_udp()
		8:
			menu_state = 0
			built_count = 0
	# Surface_Step.gml:76-90: held, F4 / the pad's Other2 shows the keys of a file with
	# shuffled keys, F3 / Other1 the found hints; not on the MAP page.
	_hold_keys = false
	_hold_hints = false
	if menu_state != 0 and tab != Tab.MAP:
		var kreq := Input.is_physical_key_pressed(KEY_F4) or GameInput.other_held(2)
		var hreq := Input.is_physical_key_pressed(KEY_F3) or GameInput.other_held(1)
		_hold_keys = kreq and not hreq and SaveGame.setting("_Randomize_Key_Locations") != 0
		_hold_hints = hreq and not kreq and RandoData.npc_hints_active()
	if menu_state == 0:
		hide()
	queue_redraw()
	return menu_state == 0


## What PauseMenu_udp.gml takes from the menu's state for this frame's drawing.
func _udp() -> void:
	_u_built = built_count
	_u_state = menu_state
	_u_tab = tab
	_u_prev = tab_prev
	_u_dir = state_dir
	_u_off = Vector2i(map_clm_off, map_row_off)


# ================================ input ====================================
## PauseMenu_update_2a.gml. Turning a page and moving a cursor never share a frame.
func _update_2a() -> void:
	if _timer > 0:
		_timer -= 1
		if _timer == 0:
			tab = _delayed[0]
			tab_prev = _delayed[1]
			state_dir = _delayed[2]
			menu_state = 4
		_udp()
		return
	_udp()
	if GameInput.pause_pressed:
		menu_state = 6
		return
	match tab:
		Tab.SPELL:
			var v := GameInput.cursor_v() if Player.spells_learned != 0 else 0
			if v != 0:
				_step_spell(1 if (v & GameInput.D) else -1)
				Svc.audio.play("_CursorSpellMenu")
			if Player.spells_learned & spell_selected:
				_push_selection()
			var mn := _main()
			if mn != null and "spell_ready_flash" in mn:
				mn.spell_ready_flash = 0
			if v != 0:
				return
		Tab.ITEM:
			_cancel_spell()
		Tab.MAP:
			_cancel_spell()
			if Player.current_dungeon > 0 and _scroll_dungeon_map():
				return
	if GameInput.jump_pressed:
		_turn_page(1)
	elif GameInput.attack_pressed:
		_turn_page(-1)


## :106-140. SPELL, ITEM and MAP go round; the page left behind stays in tab_prev.
func _turn_page(dir: int) -> void:
	var t := (tab + dir) & 3
	t = (t + dir * int(t == 0)) & 3
	Svc.audio.play("_CursorSpellMenu")
	if t == Tab.MAP or tab == Tab.MAP:
		_delayed = [t, tab, dir * DUR_ARROW_BLINK]
		_timer = 2
		state_dir = 0
	else:
		tab_prev = tab
		tab = t
		state_dir = dir * DUR_ARROW_BLINK
		menu_state = 4


## The next known spell that way round.
func _step_spell(dir: int) -> void:
	for i in SPELL_COUNT:
		var idx := _bit_num(spell_selected) - 1
		idx = (idx + SPELL_COUNT + dir) % SPELL_COUNT
		spell_selected = 1 << idx
		if Player.spells_learned & spell_selected:
			break


## bitNum (GM): 1-based index of the highest set bit (bit 1 -> 1).
static func _bit_num(v: int) -> int:
	var n := 0
	while v > 0:
		v >>= 1
		n += 1
	return n


## PauseMenu_update_1a.gml:1-22, while the window opens: the cursor goes to the
## first known spell if it is on an unknown one, and that spell is queued.
func _pick_known_spell() -> void:
	if Player.spells_learned == 0:
		return
	if not (Player.spells_learned & spell_selected):
		for i in SPELL_COUNT:
			spell_selected = 1 << i
			if spell_selected & Player.spells_learned:
				break
	if Player.spells_learned & spell_selected:
		_push_selection()
	else:
		_cancel_spell()


## PauseMenu_update_2a.gml:50-66: the ITEM and MAP tabs clear the queued spell
## (mod_SPELL_CANCEL 1).
func _cancel_spell() -> void:
	var mn := _main()
	if mn != null and "spell_ready" in mn:
		mn.spell_ready = 0


## Queue the selection (GM: spell_ready = spell_selected while learned).
func _push_selection() -> void:
	var mn := _main()
	if mn != null and "spell_ready" in mn:
		mn.spell_ready = spell_selected


func _main() -> Node:
	return get_tree().current_scene if is_inside_tree() else null


## GM display name of a spell bit: FAIRY reads CUCCO once the upgrade is in use
## (HUD_Step.gml, PauseMenu_draw_spell_menu.gml:23-26).
static func spell_name(bit: int) -> String:
	if bit == 8 and Player.cucco2_acquired and Player.cucco2_option:
		return "CUCCO"
	return SPELL_NAMES[_bit_num(bit) - 1]


# =============================== drawing ===================================
## PauseMenu_Draw.gml: background, frame, the page, the map, the page letters.
func _draw() -> void:
	var x0 := GmView.menu_x()                               # Window_xl0
	if _u_built > 0:
		_draw_window(x0)
	if _hold_keys:                                          # Surface_Draw_End.gml:52-59
		_draw_keys_panel()
	if _hold_hints:
		_draw_hints_panel(x0)


func _draw_window(x0: int) -> void:
	var sec := clampi(_u_built, 1, ANIM_FRAMES_DEF)
	var ext := maxi(0, _u_built - ANIM_FRAMES_DEF) << 1     # Window_extra_draw_clms
	var dx := x0 - (ext << 3)                               # drawX
	var h := ((sec << 1) + int(sec == ANIM_FRAMES_DEF)) << 3
	var yb := Y_BASE + h                                    # Window_yb
	draw_rect(Rect2(dx, Y_BASE, WINDOW_W0 + (ext << 3), h), _backdrop())
	# Window_draw_data_state: while the map unrolls the page before it stays up
	var page := _u_prev if _u_tab == Tab.MAP and _u_state < 5 else _u_tab
	var w0 := 8 if ext > 0 else 0
	var frame := _frame_tex(page)
	draw_texture_rect_region(frame, Rect2(x0 + w0, Y_BASE, WINDOW_W0 - w0, h),
		Rect2(frame.get_width() - WINDOW_W0 + w0, 0, WINDOW_W0 - w0, h))
	if ext > 0:
		var fm := _frame_tex(Tab.MAP)
		draw_texture_rect_region(fm, Rect2(dx, Y_BASE, ext << 3, h), Rect2(0, 0, ext << 3, h))
		draw_texture_rect_region(fm, Rect2(x0, Y_BASE, 8, h),
			Rect2(fm.get_width() - WINDOW_W0, 0, 8, h))
	if _u_tab == Tab.SPELL or (_u_prev == Tab.SPELL and _u_state < 5 and _u_tab != Tab.ITEM):
		_draw_spells(x0, sec)
	if _u_tab == Tab.ITEM or (_u_prev == Tab.ITEM and _u_state < 5 and _u_tab != Tab.SPELL):
		_draw_items(x0, yb)
	var anim := MAP_ANIM.size() - 1
	if _u_state != 5:
		anim = clampi((ext >> 1) - 1, 0, anim)
	if ext > 0 and MAP_ANIM[anim] > 0:
		_draw_map(Vector2(dx + 8, Y_BASE + 8), MAP_ANIM[anim], anim == MAP_ANIM.size() - 1)
	if sec == ANIM_FRAMES_DEF:
		_draw_nav(x0, yb)
	if _u_tab == Tab.MAP and ext > 0 and anim == MAP_ANIM.size() - 1:
		var label := _room_area_name(_main()) if _main() != null else "???"
		var lx := dx + 8
		lx += (x0 - lx) >> 1
		UIFont.draw(self, lx - ((label.length() * 8) >> 1), yb - 16, label)


## MenuNavL/R: the neighbour pages' emblems and the buttons for them.
func _draw_nav(x0: int, yb: int) -> void:
	if _u_dir >= 0:
		UIFont.draw(self, x0 + 24, yb - 16, "B")
	if _u_dir <= 0:
		UIFont.draw(self, x0 + 80, yb - 16, "A")
	draw_texture(_icon(TAB_EMBLEM[_neighbor(-1)]), Vector2(x0 + 12, yb - 16))
	draw_texture(_icon(TAB_EMBLEM[_neighbor(1)]), Vector2(x0 + 92, yb - 16))


const TAB_EMBLEM := { Tab.NONE: "spr_menu_bottle_icon", Tab.SPELL: "spr_menu_bottle_icon",
	Tab.ITEM: "spr_Key_icon", Tab.MAP: "spr_icon_compass" }

func _neighbor(dir: int) -> int:
	var t := (_u_tab + dir) & 3
	return (t + dir * int(t == 0)) & 3


## A menu icon in PI_GUI1.
static func _icon(key: String) -> Texture2D:
	return Palette.recolored("res://assets/ui/%s_0.png" % key, Palette.GUI1)


## global.BackgroundColor_scene
func _backdrop() -> Color:
	var mn := _main()
	return mn.backdrop_color if mn != null and "backdrop_color" in mn else Color.BLACK


## MenuFrame_srf_SPELL / _ITEM / _MAP (PauseMenu_Create.gml dg_win_tdata_*,
## PauseMenu_udp.gml): the whole frame of a page; the window shows part of it.
static var _frames := {}

static func _frame_tex(page: int) -> Texture2D:
	if _frames.has(page):
		return _frames[page]
	var ts := Palette.recolored(Palette.MENU_TILES, Palette.GUI1).get_image()
	var clms := MAP_CLMS if page == Tab.MAP else WINDOW_CLMS
	var sep := clms - WINDOW_CLMS if page == Tab.MAP else -1       # the map's divider column
	var img := Image.create(clms << 3, WINDOW_ROWS << 3, false, Image.FORMAT_RGBA8)
	for r in WINDOW_ROWS:
		for cl in clms:
			var side := cl == 0 or cl == clms - 1
			var t := -1
			if r == 0 or r == WINDOW_ROWS - 1:
				t = 2 if side or (cl == sep and r > 0) else 0
			elif r == WINDOW_ROWS - 3:
				t = 1 if side else (2 if cl == sep else 0)
			elif side or (cl == sep and r == WINDOW_ROWS - 2):
				t = 1
			elif page != Tab.MAP and page != Tab.ITEM and r == 2:
				t = 0                                       # the line under MAGIC
			if t >= 0:
				img.blit_rect(ts, Rect2i(t << 3, 16, 8, 8), Vector2i(cl << 3, r << 3))
	if page == Tab.ITEM:
		var wd := (WINDOW_CLMS - 2) << 3                    # Items_Bar1..3: y, height, colour
		for b in [[53, 4, 0], [54, 2, 2], [86, 1, 0], [87, 2, 2], [110, 2, 2], [112, 1, 0]]:
			img.fill_rect(Rect2i(8, b[0], wd, b[1]), Palette.GUI1[b[2]])
	_frames[page] = ImageTexture.create_from_image(img)
	return _frames[page]


# ============================== SPELL page =================================
## PauseMenu_draw_spell_menu.gml: MAGIC and what is left of it, then one fixed row per
## spell; unknown ones stay empty. mod_MENU_SPELLS_XOFF / _YOFF are -1 / 1.
func _draw_spells(x0: int, sec: int) -> void:
	UIFont.draw(self, x0 + 15, Y_BASE + 8, "MAGIC...%03d" % (Player.mp >> 1))
	for i in mini(sec - 1, SPELL_COUNT):
		var bit := 1 << i
		if not (Player.spells_learned & bit):
			continue
		var y := Y_BASE + 24 + (i << 4)
		if spell_selected == bit:
			draw_texture(_icon("spr_menu_bottle_icon"), Vector2(x0 + 7, y))
		var row := spell_name(bit).rpad(8, ".") + "%03d" % (Player.spell_cost(bit) >> 1)
		var cols := HUD.spell_indicator(bit)
		if cols.is_empty():
			UIFont.draw(self, x0 + 15, y, row)
		else:
			UIFont.draw_2slot(self, x0 + 15, y, row, cols[0], cols[1])


# =============================== ITEM page =================================
## dg_items beyond the 8-a-row grid of the first 16 bits (PauseMenu_Create.gml with
## POSITIONING_VER 3): bit -> x in quest 1, x later, y.
const ITEM_ROW2 := {65536: [20, 17, 71], 131072: [36, 31, 71], 262144: [56, 48, 71],
	524288: [76, 65, 71], 1048576: [93, 81, 71], 2097152: [95, 95, 127]}

## PauseMenu_udp.gml:394: the mask and the bottle show from the second quest on.
static func item_icon_visible(bit: int) -> bool:
	return (bit != 512 and bit != 2097152) or SaveGame.quest_num > 1


## Where an item bit is drawn, from the window's corner (the sprite's centre).
static func item_pos(bit: int) -> Vector2i:
	if ITEM_ROW2.has(bit):
		var r: Array = ITEM_ROW2[bit]
		return Vector2i(r[0] if SaveGame.quest_num == 1 else r[1], r[2])
	if bit == 512:
		return Vector2i(96, 70)
	var i := _bit_num(bit) - 1
	return Vector2i(14 + 12 * (i & 7), 18 + 21 * (i >> 3) - (3 if bit == 8192 else 0))


## A sprite with its origin in the middle, unless the window is not open that far.
func _spr(path: String, pal, x: int, y: int, yb: int) -> void:
	if y + 8 >= yb:
		return
	var t := Palette.baked_mob_texture(path, pal) if pal is String \
		else Palette.recolored(path, pal)
	draw_texture(t, Vector2(x - (t.get_width() >> 1), y - (t.get_height() >> 1)))


func _item_spr(spr: String, pal, x: int, y: int, yb: int) -> void:
	_spr("res://assets/items/%s_0.png" % spr, pal, x, y, yb)


## PauseMenu_draw_inventory.gml
func _draw_items(x0: int, yb: int) -> void:
	var y0 := Y_BASE
	var reg := ItemPickup.registry()
	for obj in reg:
		var bit := int(reg[obj].get("bit", 0))
		if bit <= 0 or bit > 2097152 or not (Player.items & bit) or not item_icon_visible(bit):
			continue
		var spr := str(reg[obj].sprite)
		if bit == 256:
			spr = "spr_FairyB" if (GameObj.gcounter0 & 8) == 0 else "spr_FairyA"
		elif bit == 2097152 and SaveGame.has_quest("_Bottle01_State"):
			spr = "spr_Item_Bottle_8c"
		var p := item_pos(bit)
		_item_spr(spr, "RED" if bit == 256 or bit == 2097152 else "ORG", x0 + p.x, y0 + p.y, yb)
	if Player.items & 134217728:                            # the feather, whatever is open
		var path := "res://assets/items/spr_Item_Feather_1a_0.png"
		var ft := Palette.baked_mob_texture(path, "ORG") if Player.double_jump_opt \
			else Palette.recolored(path, Palette.GUI2)
		draw_set_transform(Vector2(x0 + 56, yb - 12), -PI / 2.0, Vector2(-1, -1))
		draw_texture(ft, Vector2(-4, -8))
		draw_set_transform(Vector2.ZERO)
	for i in 6:
		_spr("res://assets/enemies/spr_Crystal_1%s_0.png" % ("a" if (Player.crystals >> i) & 1
			else "b"), Palette.GUI1, x0 + 16 + (i << 4), y0 + 100, yb)
	var keys := "A" if Player.items & Player.MAGIC_KEY_BIT else str(Player.key_count())
	var icons := [[_icon("spr_Lives_icon"), str(Player.lives), 0],
		[_icon("spr_Key_icon"), keys, 0],
		[Palette.baked_mob_texture("res://assets/ui/spr_kakusu_icon_1a_0.png", "ORG"),
			str(SaveGame.kakusu_count()), -1]]
	for i in 3:
		var y := y0 + 120 + 14 * i
		if y + 8 >= yb:
			continue
		UIFont.draw(self, x0 + 19, y, "*" + str(icons[i][1]))
		draw_texture_rect(icons[i][0], Rect2(x0 + 11, y + icons[i][2], -8 if i == 0 else 8, 8), false)
	for i in SaveGame.dolls:
		_item_spr("spr_Item_LifeDoll_1b", Player.palette_colors(0, false).slice(0, 4),
			x0 + 52 + 14 * i, y0 + 127, yb)
	if Player.items & Player.MAGIC_KEY_BIT:
		_item_spr("spr_Item_Skull_key_1a_1", "ORG", x0 + 26, y0 + 39, yb)
	if Player.items & 8388608:
		_item_spr("spr_Item_Map_2a", "ORG", x0 + 52, y0 + 148, yb)
	if Player.items & 16777216:
		_item_spr("spr_Item_Map_2b", "ORG", x0 + 62, y0 + 148, yb)
	_item_spr("spr_Item_Heart_container_" + _piece(Player.cont_pieces_hp), "RED",
		x0 + 78, y0 + 148, yb)
	_item_spr("spr_Item_Magic_container_" + _piece(Player.cont_pieces_mp), "ORG",
		x0 + 95, y0 + 148, yb)


## g.dl_cont_spr_hp / _mp: the pieces of the next container; whole once all are found.
static func _piece(pieces: int) -> String:
	return "1d" if pieces == Player.CONT_PIECE_MAX \
		else ["1a", "1b", "1c"][pieces % Player.CONT_PIECE_PER]


# ============================ MAP tab ======================================
## OW paper map (PauseMenu_draw_map.gml dispatch → **Overworld8x8**): each OW
## cell maps through the authored dm_terrain table (PauseMenu_Create:782-917,
## extracted to data/map_terrain.json) to an 8×8 tile in the DEDICATED map
## tileset bg 38 = ts_Overworld_8x8_01 — NOT a minified copy of the world
## tiles (the t11 finding). Region = TerrainTile 31×18 cells centred on the
## room's OW cell (PauseMenu_udp:139-142), drawn at 8px/cell inset (8,8) into
## the paper with a −4 surf offset, clipped to the 240×136 terrain area.
## Water animates (two surfaces on counter0&64, udp:159-172); tree edges +
## shadows come from grid adjacency (udp:184-239). Link's marker = his own
## skin sprite (MenuMapPC_OW_sprite, draw_map:99-110). Area label from
## dm_rm _Map_Area_Name (room) with the OW dg_AreaNames grid as fallback.
const MAP_PAPER_CLMS := 32     # MapPaper_CLMS / _ROWS (PauseMenu_Create.gml:29-30)
const MAP_ROWS := 19
const TERRAIN_CLMS := 31       # TerrainTile_CLMS (Create:721-724)
const TERRAIN_ROWS := 18
static var _ow_cells := PackedByteArray()   # [tile, tileset] pairs, column-major
static var _ow_w := 256
static var _ow_h := 256
static var _area_names: Array = []
static var _area_cells := PackedByteArray()
static var _room_names := {}                # "_WestA_:0" -> "NORTH CASTLE"
static var _link_frames: Array = []
static var _tears: Array = []               # dg_map_edge cells [c, r, v]
static var _menu_ts: Texture2D = null       # TS_MENU (ts_Menu01) tear tiles
static var _dngn_maps := {}                 # dungeon_maps.json (extractor)
static var _arrow_tex := {}                 # entrance arrows 702-705 by dir bit
static var _map_ts: Texture2D = null        # bg 38 ts_Overworld_8x8_01 (map art)
static var _terr1 := {}                     # map_terrain.json layer1 "ts:tile"->v
static var _terr2 := {}                     # ... layer2
const PAPER := Color("#F0BC3C")             # COLOR_PAPER = p.C_YLW2 (BGR 3980528)


func _load_ow_map() -> void:
	if not _ow_cells.is_empty():
		return
	var d := OWMapFile.terrain()
	if d.is_empty():
		return
	_ow_w = d.w
	_ow_h = d.h
	_ow_cells = d.cells
	var f2 := ModFiles.open("res://data/ow_tile_data/ow_area_names.json")
	if f2 != null:
		var d2 = JSON.parse_string(f2.get_as_text())
		if typeof(d2) == TYPE_DICTIONARY:
			_area_names = d2.get("names", [])
			_area_cells = Marshalls.base64_to_raw(str(d2.get("cells", "")))
	var f3 := ModFiles.open("res://data/room_area_names.json")
	if f3 != null:
		var d3 = JSON.parse_string(f3.get_as_text())
		if typeof(d3) == TYPE_DICTIONARY:
			_room_names = d3
	var f4 := ModFiles.open("res://data/map_tears.json")
	if f4 != null:
		var d4 = JSON.parse_string(f4.get_as_text())
		if typeof(d4) == TYPE_DICTIONARY:
			_tears = d4.get("cells", [])
	_menu_ts = load("res://assets/tilesets/ts_Menu01.png")
	_map_ts = load("res://assets/tilesets/ts_Overworld_8x8_01.png")
	var f5 := ModFiles.open("res://data/map_terrain.json")
	if f5 != null:
		var d5 = JSON.parse_string(f5.get_as_text())
		if typeof(d5) == TYPE_DICTIONARY:
			_terr1 = d5.get("layer1", {})
			_terr2 = d5.get("layer2", {})


## MenuMapPC_OW_sprite: the figure's eight overworld frames in Link's current look.
static var _link_look := []

static func _link_frame(fr: int) -> Texture2D:
	var look := [PCSkins.current, Player.palette_colors(0, false)]
	if look != _link_look:
		_link_look = look
		_link_frames.clear()
		var atlas: Texture2D = load(Player.SKIN_ATLAS) if PCSkins.current == 0 \
			else PCSkins.texture(PCSkins.current)
		var img := atlas.get_image()
		for n in 8:
			_link_frames.append(_pc_baked(img.get_region(Rect2i(n * 64 + 28, 6 * 64 + 24, 8, 16))))
	return _link_frames[fr]


## A picture in Link's palette, PI_PC1.
static func _pc_baked(img: Image) -> Texture2D:
	img.convert(Image.FORMAT_RGBA8)
	var from := []
	for k in Player.PC_PALETTE:
		from.append(Color(k))
	var to := Player.palette_colors(0, false)
	for y in img.get_height():
		for x in img.get_width():
			var n := from.find(img.get_pixel(x, y))
			if n >= 0:
				img.set_pixel(x, y, to[n])
	return ImageTexture.create_from_image(img)


## MenuMapPC_DUNGEON_SPRITE 672, in PI_PC1 as it is now (PauseMenu_draw_map.gml:100).
static func _dngn_marker() -> Texture2D:
	return Palette.recolored("res://assets/ui/spr_Lives_icon_0.png",
		Array(Player.palette_colors(0, false)))


## The GM label rule (PauseMenu_update.gml:59-70): in a scene, the ROOM's
## dm_rm "_Map_Area_Name" wins; the OW cell grid is the overworld/fallback.
## Undisguised Bulblin is an explicit "???" override (:59-62) — the "BULBLIN"
## row IS authored and shows while disguised.
func _room_area_name(mn: Node) -> String:
	if "current_town" in mn and str(mn.current_town) == "_Bulblin" \
			and "player" in mn and mn.player != null \
			and not mn.player.disguise_enabled:
		return "???"
	# :63-66 in an encounter: the overworld area of the cell it began on
	if "ow_encounter_type" in mn and mn.ow_encounter_type != 0:
		return _area_name_at(mn.ow_pcrc)
	# S5 overlay (PauseMenu_update GMX:86-87): the room's shuffled
	# `<rm_name>_Map_Area_Name` wins over the static _room_names lookup.
	if "current_room" in mn:
		var ov = RandoData.rd(str(mn.current_room) + "_Map_Area_Name")
		if ov != null:
			return str(ov)
	if "current_room" in mn:
		var rm := str(mn.current_room)          # e.g. "_WestA_00", "_PalcA_D"
		var i := rm.rfind("_")
		if i > 0:
			var key := rm.substr(0, i + 1) + ":" + str(rm.substr(i + 1).hex_to_int())
			if _room_names.has(key):
				return str(_room_names[key])
	return "???"


func _area_name_at(c: Vector2i) -> String:
	var i := c.x * _ow_h + c.y              # column-major like the tsrc grid
	if i >= 0 and i < _area_cells.size() and not _area_names.is_empty():
		var n := int(_area_cells[i])
		if n < _area_names.size():
			return str(_area_names[n])
	return ""


## PauseMenu_udp.gml:139-140: the shuffled `<rm_name>_OWRC` row (R5 S6), else the
## room's own row, else pcrc_map.
func _link_ow_cell(mn: Node) -> Vector2i:
	if "current_room" in mn:
		var ov = RandoData.rd(str(mn.current_room) + "_OWRC")
		if ov != null:
			var v := int(ov)
			return Vector2i(v & 255, (v >> 8) & 255)
		if "ow_exit_table" in mn:
			var row = mn.ow_exit_table.get("rooms", {}).get(str(mn.current_room))
			if row != null:
				return Vector2i(int(row[0]), int(row[1]))
	if "ow_pcrc_map" in mn:
		return mn.ow_pcrc_map
	return Vector2i(-1, -1)


## PauseMenu_draw_map.gml. `org` = MapArea_xl/yt, `clms` = the paper's drawn columns:
## it is unrolled from its right end, `full` once it lies open.
func _draw_map(org: Vector2, clms: int, full: bool) -> void:
	var mn := _main()
	if mn == null:
		return
	_load_ow_map()
	var pw := (clms << 3) - 4
	var paper := Rect2(org + Vector2(2, 2), Vector2(pw, (MAP_ROWS << 3) - 4))
	draw_rect(paper, PAPER)
	if Player.current_dungeon > 0:
		if clms > 2:
			_draw_dungeon_cells(org, clms)
	else:
		_draw_terrain(org, clms, mn)
	_draw_paper_tears(paper, org + Vector2((clms - MAP_PAPER_CLMS) << 3, 0))
	if not full:
		return
	if Player.current_dungeon == 0:
		# the figure at the paper's middle (PauseMenu_udp.gml:499-511), PC_draw_YOFF -2
		draw_texture(_link_frame(_map_link_frame(mn)), org + Vector2(124, 67))
	elif GameObj.gcounter0 & 32:
		var cell := dngn_pc + _u_off
		if Rect2i(0, 0, DNGN_WIN_CLMS, DNGN_WIN_ROWS).has_point(cell):
			var at := org + Vector2(8, 8) + Vector2(cell) * 8.0
			var left: bool = _player != null and is_instance_valid(_player) and _player.x_scale < 0
			draw_texture_rect(_dngn_marker(), Rect2(at, Vector2(-8 if left else 8, 8)), false)


## PauseMenu_Draw_map_Overworld8x8.gml: 31x18 cells around the room's overworld cell,
## held at the right end, seen through the paper's inside.
func _draw_terrain(org: Vector2, clms: int, mn: Node) -> void:
	if "ow_tiles" in mn and not mn.ow_tiles.is_empty():
		_ow_cells = mn.ow_tiles                # dg_tsrc, what he opened and broke included (PauseMenu_udp.gml:155)
	if _ow_cells.is_empty() or _map_ts == null:
		return
	var tx := 8 if clms == MAP_PAPER_CLMS else 4
	var w := (clms << 3) - 8 - tx
	var clip := Rect2(org + Vector2(tx, 8), Vector2(w, 136))
	var at := org + Vector2(tx - (244 - w), 4)
	var centre := _link_ow_cell(mn)
	var c0 := centre.x - (TERRAIN_CLMS >> 1)
	var r0 := centre.y - (TERRAIN_ROWS >> 1)
	var surf := 0 if (GameObj.gcounter0 & 64) else 1        # current_terrain_surf_idx
	for j in TERRAIN_ROWS:
		for i in TERRAIN_CLMS:
			var t12 := _terrain_pair(c0 + i, r0 + j, surf)
			for t in [t12.x, t12.y]:
				if t >= 0:
					_draw_clipped_8(_map_ts, t, at + Vector2(i, j) * 8.0, clip)


## PauseMenu_udp.gml:506-509: the figure faces the way Link does in the room, as
## it lies on the overworld (g.rm_ow_dir: &1 the room runs north-south, &2 it runs
## the other way round). 0-1 right, 2-3 left, 4-5 down, 6-7 up.
func _map_link_frame(mn: Node) -> int:
	var axis := 0
	if "ow_exit_table" in mn and "current_room" in mn:
		axis = int(mn.ow_exit_table.get("axis", {}).get(str(mn.current_room), 0))
	var xs := 1
	if "player" in mn and mn.player != null and mn.player.x_scale < 0:
		xs = -1
	return ((axis & 1) << 2) + (2 if xs < 0 else 0) + (axis & 2) * xs \
		+ (1 if (GameObj.gcounter0 & 31) > 17 else 0)


## Low byte of the OW tsrc grid at (c,r) — the tree-adjacency probe (GM reads
## `ds_grid_get(dg_tsrc, c, r) & 255`). Out of range = 255 (never a tree).
func _tsrc_low(c: int, r: int) -> int:
	if c < 0 or r < 0 or c >= _ow_w or r >= _ow_h:
		return 255
	return int(_ow_cells[(c * _ow_h + r) * 2])


static func _is_tree(t: int) -> bool:
	return t >= 48 and t <= 53


## Resolve one OW cell to its (layer1, layer2) 8×8 map-tile pair — the exact
## PauseMenu_udp:146-253 walk: authored dm_terrain lookups, the animated-water
## variants, the Layer2 232 frame, and the tree edge/shadow adjacency rules.
## Returns Vector2i(-1,-1) parts for "nothing to draw".
func _terrain_pair(gc: int, gr: int, surf: int) -> Vector2i:
	if gc < 0 or gr < 0 or gc >= _ow_w or gr >= _ow_h:
		return Vector2i(-1, -1)
	var idx := (gc * _ow_h + gr) * 2
	var tile := int(_ow_cells[idx])
	var ts := int(_ow_cells[idx + 1])
	var t2 := -1
	var t3 := -1
	if ts == 5 and (tile == 128 or tile == 132):
		# TSRC_WATER01/02 (Overworld_Create:22-23): checkerboard + blink frame
		t2 = (130 if tile == 128 else 134) + (gc & 1) \
			+ ((0 if (surf & 1) else 1) << 1) + ((gr & 1) << 4)
	else:
		t2 = int(_terr1.get("%d:%d" % [ts, tile], -1))
	if t2 == -1:
		return Vector2i(-1, -1)
	t3 = int(_terr2.get("%d:%d" % [ts, tile], -1))
	if t3 == 232:
		t3 += (surf & 1)                      # the monster-den flicker
	elif t3 == -1:
		# tree edges + shadows (udp:184-239): a tree cell gets a left-edge
		# piece (0 = mid-canopy, 1 = west edge); a non-tree cell bordered by
		# trees (left / below) gets the canopy-shadow piece 5/6/7; both are
		# then row-shifted +16 (tsrc 49/53) or +8 (50/51) by the tree type.
		var t4 := -1
		if _is_tree(tile):
			t4 = tile
			t3 = 0 if _is_tree(_tsrc_low(gc - 1, gr)) else 1
		else:
			var ta := _tsrc_low(gc - 1, gr)
			var tb := _tsrc_low(gc, gr + 1)
			if _is_tree(ta) and _is_tree(tb):
				t4 = ta
				t3 = 7
			elif _is_tree(ta):
				t4 = ta
				t3 = 6
			elif _is_tree(tb):
				t4 = tb
				t3 = 5
		if t3 != -1 and t4 != -1:
			if t4 == 49 or t4 == 53:
				t3 += 16
			elif t4 == 50 or t4 == 51:
				t3 += 8
	return Vector2i(t2, t3)


## Draw the map tileset's 8×8 tile `v` at `pos`, clipped to `clip` (GM draws
## the terrain surf through draw_surface_part — edge cells show partially).
func _draw_clipped_8(tex: Texture2D, v: int, pos: Vector2, clip: Rect2) -> void:
	var dest := Rect2(pos, Vector2(8, 8)).intersection(clip)
	if not dest.has_area():
		return
	var src := Rect2(float((v & 15) << 3) + (dest.position.x - pos.x),
		float(((v >> 4) & 15) << 3) + (dest.position.y - pos.y),
		dest.size.x, dest.size.y)
	draw_texture_rect_region(tex, dest, src)


## The torn edge (dg_map_edge, MapTears_srf in PauseMenu_draw_map.gml): white tiles of
## g.TS_MENU painted in C_ALPHA0, which the palette shader cuts out of the paper, so
## the window's background shows. A tile flips on the axis whose bit 64 / 128 is set.
## `org` is the corner of the whole edge; it is cut to the paper.
func _draw_paper_tears(paper: Rect2, org: Vector2) -> void:
	var fill := _backdrop()
	if _menu_ts == null:
		return
	for cell in _tears:
		var v := int(cell[2])
		var fx := v != 254 and (v & 64) != 0
		var fy := v != 254 and (v & 128) != 0
		var sx := ((v >> 0) & 15) << 3
		var sy := (((v >> 4) & 15) << 3) if v == 254 else 0
		var tp := org + Vector2(int(cell[0]) * 8, int(cell[1]) * 8)
		var dest := Rect2(tp, Vector2(8, 8)).intersection(paper)
		if not dest.has_area():
			continue
		# trim the source by the clipped amounts; on a flipped axis the near
		# dest edge maps to the FAR source edge, so the trims swap sides
		var tl := dest.position - tp                        # left/top trim
		var br := (tp + Vector2(8, 8)) - dest.end           # right/bottom trim
		var s := Rect2(Vector2(sx, sy), Vector2(8, 8))
		s.position.x += br.x if fx else tl.x
		s.position.y += br.y if fy else tl.y
		s.size = dest.size
		var corner := dest.position + Vector2(dest.size.x if fx else 0.0,
			dest.size.y if fy else 0.0)
		draw_set_transform(corner, 0.0, Vector2(-1 if fx else 1, -1 if fy else 1))
		draw_texture_rect_region(_menu_ts, Rect2(Vector2.ZERO, dest.size), s,
			fill)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---- dungeon map branch (PauseMenu_draw_map_dungeon; UI addendum A3) ------

## The GM paper is 32 cells wide; the dungeon draw window is paper−2 with a
## 1-cell pad (PauseMenu_Create:28-40). Centering per PauseMenu_update_1a:
## centre the whole map; PC-biased clamps when it overflows; a second clamp
## keeps the visited region in view when it fits.
const DNGN_WIN_CLMS := 30
const DNGN_WIN_ROWS := 17
const DNGN_PAD := 1


## One axis of the dungeon-map centering (PauseMenu_update_1a:27-58 [V]):
## centre the whole extent on the paper; when it overflows the window,
## bias toward the PC cell with clamps, then keep the visited span in view
## when it fits. Static for probe_ui.
static func dngn_center_off(extent: int, pc: int, vis_lo: int, vis_hi: int,
		win: int, paper_cells: int) -> int:
	var off := (paper_cells >> 1) - (extent >> 1)
	if extent > win:
		if pc >= 0:
			off += (extent >> 1) - pc
		off = GameObj.gm_clamp(off, win - (extent + DNGN_PAD), DNGN_PAD)
		if (vis_hi - vis_lo + 1) <= win:
			off = GameObj.gm_clamp(off, -vis_lo + DNGN_PAD, win - (vis_hi + DNGN_PAD + 1))
	return off


static func _load_dungeon_maps() -> void:
	if not _dngn_maps.is_empty():
		return
	var f := ModFiles.open("res://data/dungeon_maps.json")
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			_dngn_maps = d
	for dirbit in [[1, "spr_arrow_6_rgt"], [2, "spr_arrow_6_lft"],
			[4, "spr_arrow_6_dwn"], [8, "spr_arrow_6_up"]]:
		_arrow_tex[dirbit[0]] = _icon(dirbit[1])


## dngn_map_pc_rc: the map cell of the last page he was on that has one
## (update_explored_data.gml:52-58).
static var dngn_pc := Vector2i.ZERO

static func note_page(room: String, page: int) -> void:
	if Player.current_dungeon <= 0:
		return
	_load_dungeon_maps()
	for t in _dngn_maps.get(str(Player.current_dungeon), {}).get("tiles", []):
		if not t.has("elev") and int(t.page) == page and str(t.room) == room:
			dngn_pc = Vector2i(int(t.clm), int(t.row))
			return


static func _cell_explored(t: Dictionary) -> bool:
	if DevFlags.map_show_all:
		return true
	if t.has("elev"):
		for L in t.elev:
			if SaveGame.is_explored(str(L[0]), int(L[1])):
				return true
		return false
	return SaveGame.is_explored(str(t.room), int(t.page)) \
		or SaveGame.is_explored(str(t.tile), int(t.page))     # saves from before 2026-12-22


## [clms, rows, left, right, top, bottom] of the palace's map; the last four span the
## explored cells (update_dngn_vis_rc.gml), empty when there is none.
func _dungeon_extent() -> Array:
	_load_dungeon_maps()
	var m: Dictionary = _dngn_maps.get(str(Player.current_dungeon), {})
	var e := [int(m.get("clms", 0)), int(m.get("rows", 0)), 1024, -1024, 1024, -1024]
	for t in m.get("tiles", []):
		if _cell_explored(t):
			e[2] = mini(e[2], int(t.clm))
			e[3] = maxi(e[3], int(t.clm))
			e[4] = mini(e[4], int(t.row))
			e[5] = maxi(e[5], int(t.row))
	return e


## PauseMenu_update_1a.gml:23-58
func _centre_dungeon_map() -> void:
	var e := _dungeon_extent()
	map_clm_off = dngn_center_off(e[0], dngn_pc.x, e[2], e[3], DNGN_WIN_CLMS, MAP_PAPER_CLMS)
	map_row_off = dngn_center_off(e[1], dngn_pc.y, e[4], e[5], DNGN_WIN_ROWS, MAP_ROWS)


## PauseMenu_update_2a.gml:69-104: the arrows scroll a map whose explored part does not
## fit the paper. True on the frames it moved.
func _scroll_dungeon_map() -> bool:
	var e := _dungeon_extent()
	var can_x: bool = e[3] - e[2] + 1 >= DNGN_WIN_CLMS
	var can_y: bool = e[5] - e[4] + 1 >= DNGN_WIN_ROWS
	if not can_x and not can_y:
		return false
	var hx := GameInput.cursor_h()
	var hy := GameInput.cursor_v()
	if hx == 0 and hy == 0:
		return false
	if can_x and hx != 0:
		map_clm_off = GameObj.gm_clamp(map_clm_off - (1 if hx & GameInput.R else -1),
			DNGN_WIN_CLMS - (e[0] + DNGN_PAD), DNGN_PAD)
	if can_y and hy != 0:
		map_row_off = GameObj.gm_clamp(map_row_off - (1 if hy & GameInput.D else -1),
			DNGN_WIN_ROWS - (e[1] + DNGN_PAD), DNGN_PAD)
	Svc.audio.play("_CursorSpellMenu")
	return true


## PauseMenu_draw_map_dungeon.gml, in PI_GUI1: the explored cells the unrolled part of
## the paper holds, with blinking arrows at the open entrances.
func _draw_dungeon_cells(org: Vector2, clms: int) -> void:
	_load_dungeon_maps()
	var m: Dictionary = _dngn_maps.get(str(Player.current_dungeon), {})
	var ts := Palette.recolored(Palette.MENU_TILES, Palette.GUI1)
	for t in m.get("tiles", []):
		if not _cell_explored(t):
			continue
		var cc := clms - MAP_PAPER_CLMS + 1 + map_clm_off + int(t.clm)
		var rr := 1 + map_row_off + int(t.row)
		if cc < 1 or cc >= clms - 1 or rr < 1 or rr >= 1 + DNGN_WIN_ROWS:
			continue
		var tsrc := int(t.tsrc)
		var sx := int(t.get("sx", 1))
		var sy := int(t.get("sy", 1))
		var tp := org + Vector2(cc, rr) * 8.0
		draw_set_transform(tp + Vector2(8 if sx < 0 else 0, 8 if sy < 0 else 0), 0.0,
			Vector2(sx, sy))
		draw_texture_rect_region(ts, Rect2(0, 0, 8, 8),
			Rect2((tsrc & 15) << 3, ((tsrc >> 4) & 15) << 3, 8, 8))
		draw_set_transform(Vector2.ZERO)
		if t.has("elev") or not (GameObj.gcounter0 & 32):
			continue
		for en in m.get("entrances", []):
			if str(en.room) != str(t.room) or int(en.page) != int(t.page) \
					or int(en.get("open", 1)) == 0:
				continue
			var dirb := int(en.dir)
			var at := tp                                     # the arrow's 8x8 corner
			if dirb == 0:
				dirb = 4
				at.y -= 3
			else:                                            # DngnEntranceArrow_XYOff 8
				at.x += 8 * (1 if dirb & 1 else (-1 if dirb & 2 else 0))
				at.y += 8 * (1 if dirb & 4 else (-1 if dirb & 8 else 0))
			draw_texture(_arrow_tex[dirb], at)


# =========================== held panels ===================================
## draw_rando_hints.gml: the found hints left of the window, 44 letters of the 6x6 font
## wide; a hint whose item was found is grey.
func _draw_hints_panel(x0: int) -> void:
	const CH := 6                         # RandoHintsRecorder_Font_CHAR_SIZE
	var pw := ((16 + 4 + 44 * CH) >> 3) << 3
	var px := maxi(x0 + GmView.xl - 8 - pw, GmView.xl + 8)
	px = ((px >> 3) << 3) - GmView.xl
	var rows := RandoData.found_hint_rows()
	var count := maxi(rows.size(), 1)
	var hh := 28 + count * CH + (count - 1) * 2
	hh = ((hh >> 3) << 3) + (8 if (hh % 8) != 0 else 0)
	draw_rect(Rect2(px, Y_BASE, pw, hh), Color.BLACK)
	Palette.draw_menu_frame(self, Rect2(px, Y_BASE, pw, hh))
	var head := "--- HINTS ---"
	UIFont.draw(self, px + (pw >> 1) - head.length() * 4, Y_BASE + 8, head)
	var ty := Y_BASE + 19
	var tx := px + 10
	if rows.is_empty():
		UIFont.draw_small(self, tx, ty, "NO HINTS FOUND YET!", Palette.GUI1[0])
		return
	for row in rows:
		var found: bool = row[3]
		var cx := float(tx)
		var c_txt := Color("#747474") if found else Color("#FCFCFC")      # C_GRY3 / C_WHT1
		var c_itm := Color("#A7A9A7") if found else Color("#4CDC48")      # C_GRY2 / C_GRN2
		cx += UIFont.draw_small(self, cx, ty, str(row[0]), c_txt)
		cx += UIFont.draw_small(self, cx, ty, str(row[1]), c_itm)
		UIFont.draw_small(self, cx, ty, str(row[2]), c_txt)
		ty += CH + 2


## draw_key_stats.gml: per palace the keys found, how many there are and those left.
func _draw_keys_panel() -> void:
	var pr := Rect2(48, 48, 14 * 8, 32 + 6 * 12)
	draw_rect(pr, Color.BLACK)
	Palette.draw_menu_frame(self, pr)
	UIFont.draw(self, 56, 56, "--- KEYS ---")
	for i in range(1, 7):
		var ty := 72 + 12 * (i - 1)
		var got := str(Player.keys_acquired_by_dungeon.get(i, 0))
		var total := str(RandoData.dungeon_key_total(i))
		var tx := 56 + 16 + 16
		UIFont.draw(self, 56, ty, "P%d" % i)
		UIFont.draw(self, tx, ty, got)
		tx += got.length() * 8
		draw_texture(_icon("spr_text_slash_forward"), Vector2(tx, ty))
		tx += 8
		UIFont.draw(self, tx, ty, total)
		tx += total.length() * 8 + 16
		draw_texture(_icon("spr_Key_icon"), Vector2(tx, ty))
		UIFont.draw(self, tx + 8, ty, "*%d" % Player.key_count(i))
