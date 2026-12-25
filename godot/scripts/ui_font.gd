class_name UIFont
## GM game-font (spr_Font1) text renderer. Char → glyph index via the GM charset
## (gml_Script_draw_text_.gml:41 — text is uppercased first). 53 glyphs, 8×8
## white-on-transparent in assets/ui/font/gNN.png (extracted + recolored from
## spr_Font1); modulate for colour. Shared by the HUD, and later the dialogue
## box + pause menu.

const CHARSET := " _/\\()*+-.,:'%&!?0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const WRONG_CHAR := "res://assets/sprites_all/spr_Text_WrongChar/spr_Text_WrongChar_0.png"
const GLYPH_W := 8
const GLYPH_H := 8
static var _glyphs := {}

# --- 2-slot (body + drop-shadow) support ---------------------------------------
## GM draws every glyph through a palette (pal_swap_set): spr_Font1 pixels are
## 2 indices -- WHITE = base slot 0 (W) = the BODY, BLUE = base slot 2 (B) = the
## DROP-SHADOW ("WRBGYMKC", p_init.gml:3-46). The port's font/gNN.png kept only
## the white body; assets/ui/spr_Font1_shadow.png (extract_font_shadow.py) is the
## recovered blue-pixel mask, one 8x8 glyph per charset index at x = idx*8. This
## lets draw_2slot tint body and shadow independently -- the credits ladders, and
## GM's normal white-body/violet-shadow text. Default text stays single-colour
## via draw() (unchanged); only callers that opt into 2 colours pay for it.
const SHADOW_SHEET := "res://assets/ui/spr_Font1_shadow.png"
static var _shadow_glyphs := {}
static var _shadow_img: Image

## GM's default GUI text palette PI_GUI1 = build_pal(WHT1, RED3, VLT3)
## (p_init.gml:747): the slot-2 (shadow) colour every dialogue/HUD/menu glyph
## carries. draw() renders it under the body so ALL 8x8 text reads 2-tone like
## GM. Toggle off for a run of flat text; the 6x6 option fonts (spr_Font2/3) are
## single-tone white in GM, so draw_small stays flat regardless.
const GUI_SHADOW := Color("#2038EC")   # VLT3
static var shadow_enabled := true

## GAME FONT (OptionsMenu_Other_update:64-74): draw_text_.gml:10 picks the
## default 8x8 glyph sprite from dl_game_font = [spr_Font1, spr_Font4..10]
## (g_Create:323-326) by global.game_font_idx. All 8 fonts share the charset,
## the 8x8 cell AND the 2-slot W/B model (extract_game_fonts.py verified), so
## _glyph/_shadow_glyph swap sources and every consumer (draw, draw_2slot,
## HUD, dialogue, credits) follows. Font 0 keeps the shipped gNN/spr_Font1_
## shadow atlas (the zero-risk default); fonts 1-7 slice the baked sheets.
## Explicit-sprite GM draws (FONT2/FONT3 6x6) are unaffected, as in GM.
const GAME_FONT_COUNT := 8             # global.game_font_COUNT
const GF_DIR := "res://assets/ui/game_fonts/"
static var game_font := 0              # global.game_font_idx (_Game_Font pref)
static var _gf_sheets := {}            # "body3"/"shadow3" -> Image
static var _gf_glyphs := {}            # (kind, font, idx) key -> Texture2D


static func _gf_glyph(kind: String, idx: int) -> Texture2D:
	var key := "%s_%d_%d" % [kind, game_font, idx]
	if not _gf_glyphs.has(key):
		var sk := "%s%d" % [kind, game_font]
		if not _gf_sheets.has(sk):
			var tex: Texture2D = load(GF_DIR + "font%d_%s.png" % [game_font, kind])
			_gf_sheets[sk] = tex.get_image() if tex != null else null
		var g: Texture2D = null
		var img: Image = _gf_sheets[sk]
		if img != null and (idx + 1) * GLYPH_W <= img.get_width():
			g = ImageTexture.create_from_image(
				img.get_region(Rect2i(idx * GLYPH_W, 0, GLYPH_W, GLYPH_H)))
		_gf_glyphs[key] = g
	return _gf_glyphs[key]


static func _glyph(idx: int) -> Texture2D:
	if game_font > 0:
		return _gf_glyph("body", idx)
	if not _glyphs.has(idx):
		_glyphs[idx] = load("res://assets/ui/font/g%02d.png" % idx)
	return _glyphs[idx]


static func _shadow_glyph(idx: int) -> Texture2D:
	if game_font > 0:
		return _gf_glyph("shadow", idx)
	if not _shadow_glyphs.has(idx):
		if _shadow_img == null:
			var tex: Texture2D = load(SHADOW_SHEET)
			_shadow_img = tex.get_image() if tex != null else null
		var g: Texture2D = null
		if _shadow_img != null and (idx + 1) * GLYPH_W <= _shadow_img.get_width():
			var sub := _shadow_img.get_region(Rect2i(idx * GLYPH_W, 0, GLYPH_W, GLYPH_H))
			g = ImageTexture.create_from_image(sub)
		_shadow_glyphs[idx] = g
	return _shadow_glyphs[idx]


## GM 2-slot glyph draw (draw_text_ under a text palette): the drop-shadow (base
## slot B) in `shadow`, the body (base slot W) in `body`, same charset + advance
## as draw(). Shadow first so the body reads on top (they are disjoint pixel
## sets, so ordering is only for correctness of any future overlap). Returns the
## width drawn.
static func draw_2slot(ci: CanvasItem, x: float, y: float, text: String,
		body := Color.WHITE, shadow := Color.WHITE) -> float:
	var up := text.to_upper()
	if SecretJokes.text_on:
		SecretJokes.draw_text(ci, x, y, up, [body, body, shadow])
		return up.length() * GLYPH_W
	for i in up.length():
		var idx := CHARSET.find(up[i])
		if idx > 0:                          # 0 = space (blank); -1 = unknown
			var pos := Vector2(x + i * GLYPH_W, y)
			var s := _shadow_glyph(idx)
			if s != null:
				ci.draw_texture(s, pos, shadow)
			var b := _glyph(idx)
			if b != null:
				ci.draw_texture(b, pos, body)
	return up.length() * GLYPH_W


# --- 6x6 small fonts (spr_Font2 / spr_Font3, 53 glyphs, same charset) ----------
## GM OptionsMenu rows use FONT2 (652) and the footer descriptions FONT3 (653) —
## both 6x6 white-on-transparent (OptionsMenu_Create.gml:12-15). Baked into
## single-row sheets at glyph_idx*6 (assets/ui/spr_Font{2,3}_sheet.png).
const SMALL_W := 6
static var _small_sheets := {}
static var _small_glyphs := {}


static func _small_glyph(font: int, idx: int) -> Texture2D:
	var key := font * 64 + idx
	if not _small_glyphs.has(key):
		if not _small_sheets.has(font):
			var tex: Texture2D = load("res://assets/ui/spr_Font%d_sheet.png" % font)
			_small_sheets[font] = tex.get_image() if tex != null else null
		var g: Texture2D = null
		var img: Image = _small_sheets[font]
		if img != null and (idx + 1) * SMALL_W <= img.get_width():
			g = ImageTexture.create_from_image(
				img.get_region(Rect2i(idx * SMALL_W, 0, SMALL_W, SMALL_W)))
		_small_glyphs[key] = g
	return _small_glyphs[key]


## 6x6 text (font 2 = rows, font 3 = descriptions). Returns the width drawn.
static func draw_small(ci: CanvasItem, x: float, y: float, text: String,
		color := Color.WHITE, font := 2) -> float:
	var up := text.to_upper()
	if SecretJokes.text_on:
		SecretJokes.draw_text(ci, x, y, up, [color, color, GUI_SHADOW])
		return up.length() * SMALL_W
	for i in up.length():
		var idx := CHARSET.find(up[i])
		if idx > 0:
			var g := _small_glyph(font, idx)
			if g != null:
				ci.draw_texture(g, Vector2(x + i * SMALL_W, y), color)
	return up.length() * SMALL_W


## draw_text_plus.gml: word by word; a word that would reach `xr`, and what follows a
## space that does, goes to the next line, 8 px down. Returns the bottom of the last line.
static func draw_small_wrapped(ci: CanvasItem, xl: float, xr: float, y: float,
		text: String, color := Color.WHITE, font := 3) -> float:
	var x := xl
	var words := text.split(" ")
	for i in words.size():
		var w: String = words[i]
		if not w.is_empty():
			if x + w.length() * SMALL_W >= xr:
				x = xl
				y += SMALL_W + 2
			draw_small(ci, x, y, w, color, font)
			x += w.length() * SMALL_W
		x += SMALL_W
		if i < words.size() - 1 and x >= xr:
			x = xl
			y += SMALL_W + 2
	return y + SMALL_W


## Draw `text` (uppercased like GM) on CanvasItem `ci`, top-left at (x, y).
## Unknown chars and spaces advance without drawing. Returns the width drawn.
## GM renders every 8x8 glyph 2-tone through PI_GUI1 (white body + VLT3 shadow,
## p_init.gml:747), so draw() lays the recovered shadow slot under the body —
## layout-neutral (the shadow mask carries pixels at their original in-glyph
## positions; same advance). shadow_enabled=false opts a run back to flat.
static func draw(ci: CanvasItem, x: float, y: float, text: String, color := Color.WHITE) -> float:
	var up := text.to_upper()
	if SecretJokes.text_on:
		SecretJokes.draw_text(ci, x, y, up, [color, color, GUI_SHADOW])
		return up.length() * GLYPH_W
	for i in up.length():
		var idx := CHARSET.find(up[i])
		if idx > 0:                      # 0 = space (blank glyph); -1 = unknown
			var pos := Vector2(x + i * GLYPH_W, y)
			if shadow_enabled:
				var s := _shadow_glyph(idx)
				if s != null:
					ci.draw_texture(s, pos, GUI_SHADOW)
			var g := _glyph(idx)
			if g != null:
				ci.draw_texture(g, pos, color)
		elif idx < 0:
			ci.draw_texture(Palette.recolored(WRONG_CHAR, [color, color, GUI_SHADOW]),
				Vector2(x + i * GLYPH_W, y))
	return up.length() * GLYPH_W


static func width(text: String) -> float:
	return text.length() * GLYPH_W
