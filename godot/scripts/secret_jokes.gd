class_name SecretJokes
## Two jokes of the original. Holding only Up on the gamepad for 256 steps while Bagu
## talks scrambles how Link is drawn (g._YwY_); while Error talks, the letters of every
## text (g._YxY_). Doing it again ends it (d_l0__oo__0l_b.gml). On the first of April Link
## is scrambled anyway (global.SloofLirpa_ENABLED).

const TIME := 256
const LINK_KEY := "09_00_"        # g._8w8_
const TEXT_KEY := "09_02_"        # g._8x8_

## dg_YxY_ row 0: g_Room_Start.gml:13, sprites 647..661
const FONTS := ["Font4x4_01", "Font5x5_01", "Font1", "Font1", "Font_Hyrulian",
	"Font_Hyrulian", "Font2", "Font2_1", "Font3", "Font3_1", "Font4", "Font5", "Font6",
	"Font7", "Font8", "Font9", "Font10"]
const FONT_W := {"Font4x4_01": 4, "Font5x5_01": 5, "Font2": 6, "Font2_1": 6, "Font3": 6,
	"Font3_1": 6}
## PC_init.gml:18-65: the sheet column of each behavior number
const CLM := [2, 3, 4, 0, 5, 6, 1, 7, 9, 8, 10, 13, 12, 12, 11, 14, 15]

static var text_on := false
static var link_on := false
static var text_rows := []        # dg_YxY_: [font, y scale]
static var text_shift := 0        # g._UxU_
static var link_rows := []        # dg_UwU_: [x scale, y scale, rotation]
static var link_map := range(CLM.size())        # dl_UwU_
static var _line_cache := {}
static var _held := [-1, -1]      # g._OwO_, g._OxO_
static var _april := Time.get_date_dict_from_system()


const MAP_TILES := [32, 33, 34, 35, 40, 48, 49, 50, 51, 56, 57, 58, 59]

## Overworld_refresh_tiles.gml:49-70: every step mirrors some of the tiles in view.
static func mirror_map(tml: TileMapLayer, at: Vector2i) -> void:
	if not text_on or tml == null:
		return
	for y in range(at.y - 9, at.y + 10):
		for x in range(at.x - 16, at.x + 17):
			var a := tml.get_cell_atlas_coords(Vector2i(x, y))
			if a.x >= 0 and a.y * 16 + a.x in MAP_TILES:
				var alt := TileSetAtlasSource.TRANSFORM_FLIP_H * GmEngineRng.irandom(1)
				alt |= TileSetAtlasSource.TRANSFORM_FLIP_V * GmEngineRng.irandom(1)
				tml.set_cell(Vector2i(x, y), tml.get_cell_source_id(Vector2i(x, y)), a, alt)


static func link_scrambled() -> bool:
	return link_on or (_april.month == 4 and _april.day == 1)


## `line` = the dialogue an NPC is saying, "" for none
static func step(line: String, pad_up := GameInput._gp_down("up")) -> void:
	var up := line != "" and pad_up \
		and not GameInput.held & (GameInput.L | GameInput.R) and not GameInput._gp_down("magic")
	for i in 2:
		if up and line in _lines([LINK_KEY, TEXT_KEY][i]):
			if _held[i] >= 0:
				_held[i] += 1
			if _held[i] >= TIME:
				_held[i] = -1
				var on := false
				if i == 0:
					link_on = not link_on
					on = link_on
				else:
					text_on = not text_on
					on = text_on
				GameAudio.play_file("snd_Z1_Secret.wav" if on else "snd_Flute_Item_1a.wav")
		elif _held[i] > 0:
			_held[i] -= 1
		if _held[i] == -1 and not DialogueBox.is_open:
			_held[i] = 0


static func _lines(key: String) -> Array:
	if not _line_cache.has(key):
		var d: Dictionary = SceneLoader.load_json("res://data/dialogue.json").get(key, {})
		_line_cache[key] = [str(d.get("A", "")), str(d.get("B", ""))]
	return _line_cache[key]


## PC_udp.gml:139-196 + PC_draw.gml: Link is drawn on a surface of his own, which is then
## flipped and turned around its middle
static func link_xform(gm_behavior: int, mid: Vector2) -> Transform2D:
	if link_rows.is_empty():
		return Transform2D.IDENTITY
	var r: Array = link_rows[gm_behavior]
	return Transform2D(-deg_to_rad(r[2]), Vector2(r[0], r[1]), 0.0, mid) \
		* Transform2D(0.0, -mid)


## PC_Room_Start.gml:42-80: WALK1-3, IDLE and CROUCH only trade places with each other
static func sort_costume_poses() -> void:
	const COSTUME := [0, 1, 2, 3, 6]
	var a := link_map.filter(func(b): return b in COSTUME)
	var b := link_map.filter(func(v): return not v in COSTUME)
	for i in link_map.size():
		link_map[i] = a.pop_front() if i in COSTUME else b.pop_front()


## draw_text_.gml:42-70 with the joke on: each letter from another font, some upside down
static func draw_text(ci: CanvasItem, x: float, y: float, text: String, pal: Array) -> void:
	for i in text.length():
		var row: Array = text_rows[(text_shift + i + 1) % text_rows.size()]
		var w: int = FONT_W.get(row[0], 8)
		var up: bool = i < text_rows.size() and int(text_rows[i][1]) < 0
		var idx := UIFont.CHARSET.find(text[i])
		if idx != 0:
			var path := "res://assets/sprites_all/spr_%s/spr_%s_%d.png" % [row[0], row[0], idx]
			if idx < 0 or not ResourceLoader.exists(path):
				path = UIFont.WRONG_CHAR
			var tex := Palette.recolored(path, pal)
			var sz := tex.get_size()
			ci.draw_texture_rect(tex, Rect2(x, y, sz.x, -sz.y if up else sz.y), false)
		x += w
