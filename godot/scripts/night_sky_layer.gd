class_name NightSkyLayer
extends Node2D
## GM StarSky_1 (+ Moon1) — HALLOWEEN_THEME_PLAN H4. Sources: StarSky_1_init/
## _Draw.gml, g_Create.gml:873-1088 (the 43-star table), g_Draw.gml:1-26 (the
## 4 phase-shifted 256x256 surface bakes), Moon1_init/update/draw.gml.
##
## The star field is PROCEDURAL: 43 stars x [seq idx, x, y] on a 256x256 tile
## (data/starsky.json, baked by scripts/extract_halloween_data.py). GM bakes 4
## surfaces where star color = dg_color_seq[col 1][(star_seq + surface_i) % 4]
## (GRY3/BLU4/BLU2/WHT1) and draws tile (i,j) with surface
## ((counter1 >> 4) + i + j) & 3 — a diagonal twinkle wave advancing every 16
## frames (StarSky_1_Draw.gml). The port draws the points per tile directly
## with the same phase math (43 points x a handful of tiles — cheap).
##
## AUTHORED StarSky rows (niao.json init 1336) are YEAR-ROUND — StarSky_1_init
## has NO Halloween gate; only CAM_LOCKED (screen tiling) is Halloween+town
## (init:9). On Halloween every type-A room with a non-black backdrop ALSO
## auto-gains the sky + a black backdrop (p_Room_Start.gml:32-50 — wired in
## main.populate).
##
## Moon1 (sprite 637, 64x64, PI_MOB_ORG): camera-locked top-right — X_OFF =
## viewW − 32 − 96, Y_OFF = 64 (+48 in _New_Kasuto), plus a div-1024 parallax
## drift toward the room far corner (Moon1_init:12-32, recomputed per frame).
## Depth: stars 288 (DEPTH_CLOUD+8), moon 287 — both behind the tile layers
## and behind the clouds (Scenery, z −10) → this node draws at z −12
## with the moon after the stars (in front, GM 287 < 288).

const TILE := 256

static var _cfg := {}
static var _moon_tex: Texture2D

var mn: Node = null
var cam_locked := false        # Halloween && town (StarSky_1_init:9)
var with_moon := false
var moon_new_kasuto := false


static func _load_cfg() -> void:
	if not _cfg.is_empty():
		return
	var f := ModFiles.open("res://data/starsky.json")
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_cfg = d
	if _cfg.is_empty():
		_cfg = {"stars": [], "seq": ["#747474", "#0000A8", "#3CBCFC", "#FCFCFC"]}


func setup(main_node: Node, locked: bool, moon: bool, new_kasuto: bool) -> void:
	mn = main_node
	cam_locked = locked
	with_moon = moon
	moon_new_kasuto = new_kasuto
	z_index = -12                  # behind tiles (0+) and clouds (−10)
	_load_cfg()
	if with_moon and _moon_tex == null:
		_moon_tex = load("res://assets/enemies/spr_Moon01_0.png")


func tick(_player: Player) -> void:
	queue_redraw()


## GM StarSky_1_Draw.gml:11-12 / Moon1_update.gml:3-6 place from viewXL /
## viewYT / viewXR / viewYB: the gameplay view (GmView), which carries no
## shake (GM shakes the finished application surface, Surface_Draw_End.gml:32,
## so the sky jitters WITH the world -- here via cam.offset). The camera-centre
## fallback serves only the free debug camera (no PC spawned).
func _view_rect() -> Rect2:
	if mn != null and "player" in mn and mn.player != null:
		return Rect2(GmView.xl, GmView.yt, GmView.w, GmView.h)
	if mn != null and "cam" in mn and mn.cam != null:
		var c: Vector2 = mn.cam.get_screen_center_position()
		return Rect2(c.x - 240.0, c.y - 135.0, 480.0, 270.0)
	return Rect2(0, 0, 480, 270)


func _draw() -> void:
	var stars: Array = _cfg.get("stars", [])
	var seq: Array = _cfg.get("seq", [])
	if stars.is_empty() or seq.size() < 4:
		return
	var cols := [Color(str(seq[0])), Color(str(seq[1])),
		Color(str(seq[2])), Color(str(seq[3]))]
	var view := _view_rect()
	var time := GameObj.gcounter1 >> 4               # advances every 16 frames
	var room_w: int = (mn.world.w << 3) if (mn != null and mn.world != null) else 480
	var room_h: int = (mn.world.h << 3) if (mn != null and mn.world != null) else 270
	var x0: int
	var y0: int
	var cols_n: int
	var rows_n: int
	if cam_locked:
		# screen tiling from viewXL/viewYT (StarSky_1_Draw.gml:2-16); the
		# single-row case (rm_rows == 1 / view_lock_rm & 12) forces ROWS = 1
		x0 = int(view.position.x)
		y0 = int(view.position.y)
		cols_n = int(ceilf(view.size.x / TILE)) + 1
		rows_n = 1 if room_h <= 270 else int(ceilf(view.size.y / TILE)) + 1
	else:
		# room-space tiling, culled to the view (StarSky_1_Draw.gml:18-46)
		x0 = 0
		y0 = int(view.position.y) if room_h <= 270 else 0
		cols_n = int(ceilf(room_w / float(TILE)))
		rows_n = 1 if room_h <= 270 else int(ceilf(room_h / float(TILE)))
	for j in cols_n:
		for i in rows_n:
			var tx := x0 + j * TILE
			var ty := y0 + i * TILE
			if not Rect2(tx, ty, TILE, TILE).intersects(view.grow(8)):
				continue
			var phase := (time + i + j) & 3          # ((_TIME + _i + _j) & 3)
			for s in stars:
				# color = seq[(star_seq + phase) % 4] (g_Draw.gml:16-19)
				var c: Color = cols[(int(s[0]) + phase) & 3]
				draw_rect(Rect2(tx + int(s[1]), ty + int(s[2]), 1, 1), c)
	if with_moon and _moon_tex != null:
		# Moon1: X_OFF = viewW − ww_ − 96, Y_OFF = hh_ + 32 (+48 New Kasuto),
		# + the div-1024 far-corner parallax (Moon1_init:12-32; ww_ = hh_ = 32)
		var mx := view.position.x + (480.0 - 32.0 - 96.0) \
			+ float(int(room_w - (view.position.x + 480.0)) / 1024)
		var my := view.position.y + (32.0 + 32.0 + (48.0 if moon_new_kasuto else 0.0)) \
			+ float(int(room_h - (view.position.y + 270.0)) / 1024)
		# GM x,y = the sprite CENTRE (origin 32,32); true-color art, no swap
		draw_texture(_moon_tex, Vector2(mx - 32.0, my - 32.0))
