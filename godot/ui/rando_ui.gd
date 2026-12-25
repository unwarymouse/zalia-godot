class_name RandoUI
## What the randomizer's file select screens are made of: a page is worked out as a list of
## elements (text, sprite, Link, bar, rect) with GM's coordinates, then painted.

# --- palettes as W R B (p_init.gml:1202-1204, FileSelect_Create.gml:52-57) ---
const MENU1 := Palette.GUI1
const MENU2 := [Color("#BCBCBC"), Color("#A40000"), Color("#24188C")]    # PI_GUI3
const DARK0 := Palette.GUI2
const DARK1 := [Color("#BCBCBC"), Color("#010101"), Color("#3E3E3E")]    # PI_GUI2 "WBRG"
const DARK3 := [Color("#3E3E3E"), Color("#010101"), Color("#BCBCBC")]    # PI_GUI2 "RBWG"
# the palettes of rmB_FileSelect (p_init.gml:1408-1422)
const BGR1 := [Color("#F1F2F1"), Color("#FCFCFC"), Color("#7C0800")]
const ORG := [Color("#FCFCFC"), Color("#FC9838"), Color("#D82800")]
const RED := [Color("#FCFCFC"), Color("#D82800"), Color("#7C0800")]
const BLU := [Color("#FC9838"), Color("#FC9838"), Color("#010101")]
const PC1 := [Color("#FCBCB0"), Color("#4CDC48"), Color("#887000")]
const FLASH := [PC1, ORG, RED, BLU]              # p.dg_PI_SEQ row 0

# --- fonts ---
enum { GAME, FONT2, FONT2_1, FONT3_1 }
const FONT_W := {GAME: 8, FONT2: 6, FONT2_1: 6, FONT3_1: 6}
const FONT_DIR := {FONT2_1: "spr_Font2_1", FONT3_1: "spr_Font3_1"}

## g.dl_rando_seed_SPRITES (g_Create.gml:3689-3711): the item of each nibble 0-F
const SEED_SPRITES := ["spr_Item_Candle", "spr_Item_Glove", "spr_Item_Raft",
	"spr_Item_Boots", "spr_Item_Flute", "spr_Item_Cross_1a_1", "spr_Item_Hammer",
	"spr_Item_Bracelet_1b", "spr_Item_Mirror", "spr_Item_Flower_1a", "spr_Item_Book_1b",
	"spr_Item_Meat_1a", "spr_Item_Shield_2a_2", "spr_Item_Skull_key_1a_1",
	"spr_Item_Necklace", "spr_Item_Sword_1a_3"]
const SEED_CHARS := 8                            # g.RandoSeedChar_COUNT

const POSE_STAB_DOWN := 8                        # columns of the skin sheet
const POSE_STAB_UP := 9
const PC_W := 16                                 # spr_Placement_16x32
const PC_H := 32

static var _tex := {}


# ------------------------------------------------------------------ elements
static func text(x: int, y: int, s: String, font: int, pal: Array) -> Dictionary:
	return {"t": "text", "x": x, "y": y, "s": s, "font": font, "pal": pal}


## x, y is where GM puts the sprite's origin, its middle
static func spr(x: int, y: int, name: String, pal: Array) -> Dictionary:
	return {"t": "spr", "x": x, "y": y, "s": name, "pal": pal}


static func link(x: int, y: int, pose: int, pal: Array) -> Dictionary:
	return {"t": "link", "x": x, "y": y, "pose": pose, "pal": pal}


static func rect(x: int, y: int, w: int, h: int, col: Color) -> Dictionary:
	return {"t": "rect", "x": x, "y": y, "w": w, "h": h, "col": col}


## `n` tiles of the menu frame's horizontal bar
static func bar(x: int, y: int, n: int) -> Dictionary:
	return {"t": "bar", "x": x, "y": y, "n": n}


## Rando_draw_seed.gml: the seed's highest nibble first, one item every 8 + pad px.
static func seed_icons(x: int, y: int, seed_v: int, pad := 4) -> Array:
	var out := []
	for i in range(SEED_CHARS - 1, -1, -1):
		out.append(spr(x + (8 + pad) * (SEED_CHARS - 1 - i), y,
			SEED_SPRITES[(seed_v >> (i << 2)) & 15], ORG))
	return out


## The gold slime of the requirements: body, eyes and its 2x1 px mouth.
static func kakusu(x: int, y: int) -> Array:
	return [spr(x, y, "spr_Bot2_Norm", ORG), spr(x, y, "spr_Bot_Eyes_1a_1", ORG),
		rect(x - 1, y + 3, 2, 1, ORG[2])]


## draw_text_plus.gml: adds the words of `s` to `out` and returns the bottom of the last
## line. A space or "{" ends a word, "{" also the line; a word that would reach `xr` goes
## to the next line, and so does what follows a word that ends there.
static func wrapped(out: Array, xl: int, xr: int, y: int, s: String, font: int,
		pal: Array) -> int:
	var w: int = FONT_W[font]
	var x := xl
	while not s.is_empty():
		var a := s.find(" ")
		var b := s.find("{")
		var pos := mini(a, b) if a >= 0 and b >= 0 else maxi(a, b)
		if pos != 0:
			var word := s if pos < 0 else s.left(pos)
			if x + word.length() * w >= xr:
				x = xl
				y += w + 2
			out.append(text(x, y, word, font, pal))
			x += word.length() * w
		x += w
		if pos < 0 or pos + 1 >= s.length():
			break
		s = s.substr(pos + 1)
		if pos == b or x >= xr:
			x = xl
			y += w + 2
	return y + w


# ------------------------------------------------------------------ painting
static func paint(ci: CanvasItem, elements: Array) -> void:
	for e in elements:
		match str(e.t):
			"text":
				_paint_text(ci, e)
			"spr":
				var tex := Palette.recolored(sprite_path(e.s), e.pal)
				ci.draw_texture(tex, Vector2(e.x, e.y) - (tex.get_size() * 0.5).floor())
			"link":
				var pose := link_pose(int(e.pose), e.pal)
				if pose != null:
					ci.draw_texture(pose, Vector2(e.x - 32, e.y - 32))
			"rect":
				ci.draw_rect(Rect2(e.x, e.y, e.w, e.h), e.col)
			"bar":
				var ts := Palette.recolored(Palette.MENU_TILES, MENU1)
				for i in int(e.n):
					ci.draw_texture_rect_region(ts, Rect2(e.x + (i << 3), e.y, 8, 8),
						Rect2(0, 16, 8, 8))


static func sprite_path(name: String) -> String:
	if name.begins_with("spr_Item") or name.begins_with("spr_Crystal"):
		return "res://assets/items/%s_0.png" % name
	if name.begins_with("spr_Bot"):
		return "res://assets/enemies/%s_0.png" % name
	return "res://assets/ui/%s_0.png" % name


static func _paint_text(ci: CanvasItem, e: Dictionary) -> void:
	var up: String = str(e.s).to_upper()
	if SecretJokes.text_on:
		SecretJokes.draw_text(ci, e.x, e.y, up, e.pal)
	elif e.font == GAME:
		UIFont.draw_2slot(ci, e.x, e.y, up, e.pal[0], e.pal[2])
	elif e.font == FONT2:
		UIFont.draw_small(ci, e.x, e.y, up, e.pal[0], 2)
	else:
		for i in up.length():
			var idx := UIFont.CHARSET.find(up[i])
			if idx > 0:
				ci.draw_texture(_glyph(int(e.font), idx, e.pal), Vector2(e.x + i * 6, e.y))


## spr_Font2_1 and spr_Font3_1 have a shadow colour, unlike the sheets of UIFont.
static func _glyph(font: int, idx: int, pal: Array) -> Texture2D:
	var key := [font, idx, pal[0], pal[2]]
	if not _tex.has(key):
		var dir: String = FONT_DIR[font]
		_tex[key] = Palette.recolored(
			"res://assets/sprites_all/%s/%s_%d.png" % [dir, dir, idx], pal)
	return _tex[key]


## draw_pc_skin.gml: the current skin's shield, body and sword cells, in the colours `pal`.
static func link_pose(pose: int, pal: Array) -> Texture2D:
	var key := [PCSkins.current, pose, pal[0], Player.items & (4096 | 32768)]
	if not _tex.has(key):
		var sheet_tex := PCSkins.texture()
		if sheet_tex == null:
			return null
		var sheet := sheet_tex.get_image()
		sheet.convert(Image.FORMAT_RGBA8)
		var cell := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for row in PCSkins.rows_for(Player.items):
			cell.blend_rect(sheet, Rect2i(pose * 64, int(row) * 64, 64, 64), Vector2i.ZERO)
		# rmB_FileSelect keeps Link's own PI_PC1 whatever the skin (p_Room_Start.gml:160); in
		# the others Y M K C are W R B G again (build_pal.gml:77-106)
		var to := {}
		var four: Array = pal + [Color("#010101")]
		for k in Player.PC_PALETTE:
			to[Color(str(k))] = Color(str(Player.PC_PALETTE[k])) if pal == PC1 \
				else four[to.size() & 3]
		for y in 64:
			for x in 64:
				var c := cell.get_pixel(x, y)
				if c.a > 0.0 and to.has(c):
					cell.set_pixel(x, y, to[c])
		_tex[key] = ImageTexture.create_from_image(cell)
	return _tex[key]
