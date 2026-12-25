class_name Scenery
extends Node2D
## One of the things a room sets out with data_NIAO_1a and NIAO_Room_Start.gml creates
## (data/niao.json, scripts/extract_niao.py): clouds, the storm's cloud cover, the water of a
## fountain, a fire, carved skulls and trophies on a wall. They have no part in the game but
## to be seen; stars, moon and Halloween decoration are NightSkyLayer and HalloweenProps.
## update_NIAO (g_Step_A2.gml:47) steps them, so they stand still in menus.

const CLOUD := 1324                  # Cloud_1_init
const COVER := 1329                  # CloudCover1_init
const FOUNTAIN := 1340               # Fountain_1_init
const FIRE := 1342                   # Fire1_init
const PICTURES := 1350               # AdditionalBGGraphics_init
const DEPTH_CLOUD := 280             # g_Create.gml:1253

## GO_init_palidx.gml: the orders a palette row's colours can be put in.
const ORDERS := ["WRBGYMKC", "WBRGYKMC", "RWBGMYKC", "RBWGMKYC", "BWRGKYMC", "BRWGKMYC"]

## Cloud_1_init.gml:62-127: x, y, steps for each pixel, large (32 px wide, else 24)
const CLOUDS := [[0, 0, 3, true], [64, 48, 4, true], [96, 80, 3, false], [224, 64, 2, true],
	[320, 32, 4, false], [448, 96, 2, true]]
const CLOUD_LOOP := 512              # DIST1
const CLOUD_ROWS := 112 + 24         # CloudArea_H + DIST3

## g_create_sprites.gml:12-165: CloudLarge1_SPR1, tiles of ts_Natural_1a_WRB
const COVER_TILES := [[193, 206, 193, 193, 193, 206, 193, 206],
	[202, 200, 201, 202, 200, 202, 200, 201], [203, 204, 203, 204, 203, 204, 203, 204],
	[230, 229, 230, 229, 230, 229, 230, 229]]
const COVER_W := 64

const FOUNTAIN_TILE := 243           # Fountain_1_init.gml _TSRC1, in ts_Man_made_1a_WRB

static var _cover: ImageTexture

var kind := 0
var ver := 1
var at := Vector2i.ZERO              # xl, yt as the room's data place it
var gm_depth := DEPTH_CLOUD
var permut := 0                      # palidx_permut
var move := []                       # clouds: [x, steps left]; cover: [x0, x, y, speed, rest]
var pictures: Array[Vector2i] = []
var quest := ""                      # drawn once this quest is done
var _tex: Array[Texture2D] = []
var _light := -2


## The room's object `row`, or null for one of another class. `backdrop` = its sky colour.
static func make(row: Dictionary, room: Node2D, town: String, backdrop: Color) -> Scenery:
	var s := Scenery.new()
	s.kind = int(row.init)
	s.ver = int(row.ver)
	var rc := int(row.rc)
	var rows: int = GmView.rm_h >> 3
	s.at = Vector2i((rc & 255) << 3, (rc >> 8) << 3)
	if GmView.rows_locked():
		s.at.y += (rows - 32) << 3                                     # NIAO_Room_Start.gml:21
	var data: Array = row.data
	match s.kind:
		CLOUD: s._cloud_init(rc, data, backdrop)
		COVER: s._cover_init(rc, data)
		FOUNTAIN: s._fountain_init(room, town)
		FIRE: s._fire_init()
		PICTURES: s._pictures_init(data)
		_:
			s.free()
			return null
	if s.kind in [CLOUD, COVER, FOUNTAIN]:
		var pi := 2 if s.kind == FOUNTAIN else 3                       # PI_BGR3, PI_BGR4
		var key := "bgr%d_material" % (pi + 1)
		if room.has_meta(key):
			s.material = room.get_meta(key)
		if s.permut and s.material != null:
			s.material = Palette.reordered(s.material, ORDERS[s.permut])
		s.set_meta("pal_pi", pi)
		s.set_meta("pal_order", ORDERS[s.permut])
	elif s.kind == FIRE:
		s.material = Palette.room_material("ORG")
	return s


static func brightness(c: Color) -> int:                               # get_color_brightness.gml
	return int(c.r8 * 0.2126 + c.g8 * 0.7152 + c.b8 * 0.0722)


func _cloud_init(rc: int, data: Array, backdrop: Color) -> void:
	at = Vector2i((rc & 255) << 3, (rc >> 8) << 3)
	if brightness(backdrop) < 64:
		permut = 5
	if not data.is_empty():
		permut = int(data[0])
	for c in CLOUDS:
		move.append([c[0], c[2]])
	_tex = [load("res://assets/enemies/spr_cloud_1a_0.png"),
		load("res://assets/enemies/spr_cloud_2a_0.png")]


func _cover_init(rc: int, data: Array) -> void:
	at = Vector2i((rc & 255) << 3, (rc >> 8) << 3)                     # _XOFF, _YOFF
	permut = maxi(0, int(data[0])) if data.size() > 0 else 0           # -1: as it is
	if data.size() > 1:
		gm_depth = int(data[1])
	var y := at.y + (GmView.cam_yb_max() - 9 if ver == 2 else GmView.cam_yt_min() + 9)
	var step := 14                                                     # CloudSpr1_H_ - 2
	for i in 3:
		var x0 := at.x - COVER_W / 2 + 5 * i
		move.append([x0, x0, y, (32 if ver == 2 else 24) - (i << 3), 0])
		y += step if ver == 1 else -step
		step -= (step >> 1) - 4
	at.y = int(data[2]) if data.size() > 2 else 0                      # DRAW_YOFF
	if _cover == null:
		var from: Image = (load("res://assets/tilesets/ts_Natural_1a_WRB.png") as Texture2D).get_image()
		from.convert(Image.FORMAT_RGBA8)
		var to := Image.create(COVER_W, 32, false, Image.FORMAT_RGBA8)
		for r in 4:
			for c in 8:
				var t: int = COVER_TILES[r][c]
				to.blit_rect(from, Rect2i((t & 15) << 3, (t >> 4) << 3, 8, 8), Vector2i(c << 3, r << 3))
		_cover = ImageTexture.create_from_image(to)
	_tex = [_cover]


## Its place in the drawing order is just behind the tiles of the basin.
func _fountain_init(room: Node2D, town: String) -> void:
	gm_depth = 176
	var cell := Vector2i((at.x >> 3) + 1, at.y >> 3)
	for l in room.get_children():
		var tml := l as TileMapLayer
		if tml == null or tml.get_cell_source_id(cell) < 0 \
				or tml.get_cell_atlas_coords(cell) != Vector2i(FOUNTAIN_TILE & 15, FOUNTAIN_TILE >> 4):
			continue
		for tag in SpikeTrapD.TILE_DEPTH_NAME:
			if tag in str(tml.name):
				gm_depth = SpikeTrapD.TILE_DEPTH_NAME[tag]
	gm_depth += 3
	if town == "_Nabooru":
		visible = SaveGame.has_quest("_Nabooru_Quest_Complete")
	_tex = [load("res://assets/enemies/spr_Fountain_Water_1a_1_0.png"),
		load("res://assets/enemies/spr_Fountain_Water_1b_1_0.png")]


func _fire_init() -> void:
	gm_depth = 177
	_tex = [load("res://assets/enemies/spr_Fire_1a_2_0.png")]           # ver 1, the only one placed


## The palette a row names has no effect here: the colours were taken before it was set
## (palidx_LIT), from the orange enemy row.
func _pictures_init(data: Array) -> void:
	gm_depth = int(data[2]) if data.size() > 2 else 129
	if gm_depth in [128, 144, 160, 176, 224, 240, 256, 272]:
		gm_depth += 1
	var path := "res://assets/enemies/spr_Skull_2a_WRB_0.png"
	match data[0] if data[0] is String else str(int(data[0])):
		"472": path = "res://assets/items/spr_Item_Child_0.png"
		"SPR_ITEM_TROPHY":
			path = "res://assets/items/spr_Item_Trophy_0.png"
			quest = "_Ruto_Quest_Complete"
	_tex = [load(path)]
	var xy := str(data[3])
	for i in range(0, xy.length() - 7, 8):
		pictures.append(Vector2i(xy.substr(i, 4).hex_to_int(), xy.substr(i + 4, 4).hex_to_int()))


func tick() -> void:
	match kind:
		CLOUD:                                                         # Cloud_1_Step.gml
			for i in move.size():
				move[i][1] -= 1
				if move[i][1] == 0:
					move[i][1] = CLOUDS[i][2]
					move[i][0] -= 1
					if CLOUDS[i][0] - move[i][0] >= CLOUD_LOOP:
						move[i][0] += CLOUD_LOOP
		COVER:                                                         # CloudCover1_update.gml
			for m in move:
				var n: int = m[4] + m[3]
				m[4] = n & 15
				m[1] = m[0] - absi(m[0] - (m[1] - (n >> 4))) % COVER_W
		PICTURES:
			if _light != GameObj.room_dark_level:
				_light = GameObj.room_dark_level
				material = Palette.room_material("ORG", _light)
	queue_redraw()


## Where the clouds are drawn now: [large, x, y] of the upper left corner. What stands outside
## the view is left out, which is judged before the room's own offset is added.
func cloud_spots() -> Array:
	var out := []
	var view := Rect2i(GmView.xl, GmView.yt, GmView.w, GmView.h)
	var pages: int = GmView.rm_w >> 8
	var top: int = (GmView.rm_pages_y - 1) << 8
	for i in (GmView.rm_pages_y if ver == 1 else (top + 112) / CLOUD_ROWS + 1):
		for j in CLOUDS.size():
			var y: int = CLOUDS[j][1] + ((i << 8) if ver == 1 else top - i * CLOUD_ROWS)
			var w := 32 if CLOUDS[j][3] else 24
			for k in pages + (pages & 1) + 1 + (i & 1):
				var x: int = move[j][0] + (k - 1) * CLOUD_LOOP - (CLOUD_LOOP / 2 if i & 1 else 0)
				if view.intersects(Rect2i(x, y, w, 16)):
					out.append([CLOUDS[j][3], x + (at.x if ver == 1 else 0), y + at.y])
	return out


func _draw() -> void:
	match kind:
		CLOUD:
			for c in cloud_spots():
				draw_texture(_tex[1 if c[0] else 0], Vector2(c[1], c[2]))
		COVER:
			for i in [2, 1, 0]:
				for j in GmView.rm_w / COVER_W + 2:
					draw_texture(_tex[0], Vector2(move[i][1] + COVER_W * j - COVER_W / 2,
						move[i][2] + at.y - 16))
		FOUNTAIN:
			draw_texture(_tex[1 if GameObj.gcounter1 & 8 else 0], Vector2(at))
		FIRE:                                                          # mirrored about its middle
			draw_texture_rect(_tex[0],
				Rect2(at, Vector2(16 if GameObj.gcounter1 & 8 else -16, 16)), false)
		PICTURES:
			if quest == "" or SaveGame.has_quest(quest):
				for p in pictures:
					draw_texture(_tex[0], Vector2(p) - (_tex[0].get_size() / 2).floor())
