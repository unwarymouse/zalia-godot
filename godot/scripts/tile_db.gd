class_name TileDB
## Builds runtime TileSets from the extracted GM tileset atlases.
## Static so it works from -s SceneTree probe scripts (no autoloads there).
##
## Scene banks: 128x128 png = 16x16 grid of 8x8 tiles = 256 gids per bank.
## Overworld banks: 256x256 png = 16x16 grid of 16x16 tiles.
## Missing .tsx names are either palette permutations of a shipped base
## (rendered via pal-swap in GM; alias to base art for now) or editor-only
## marker banks that are never drawn.

const SCENE_TILE := 8
const OW_TILE := 16
const TILESET_DIR := "res://assets/tilesets"

## tsx-name -> shipped png basename (palette permutations + near-matches)
const ALIASES := {
	"ts_Natural_1a_BWR": "ts_Natural_1a_WRB",
	"ts_Natural_1a_RBW": "ts_Natural_1a_WRB",
	"ts_Natural_1a_RWB": "ts_Natural_1a_WRB",
	"ts_Natural_1a_WBR": "ts_Natural_1a_WRB",
	"ts_Natural_1a_BRW": "ts_Natural_1a_WRB",
	"ts_Man_made_1a_RWB": "ts_Man_made_1a_WRB",
	"ts_Man_made_1a_BRW": "ts_Man_made_1a_WRB",
	"Natural_2a": "ts_Natural_2a_WRB",
	"ts_Overworld_1a": "ts_Overworld_1",
}

## Editor-only / data-only banks: never drawn, never warn.
const SKIP := {
	"ts_tile_marker_1a_8x8": true,
	"ts_tile_marker_1a_16x16": true,
	"ts_text_1a": true,
	"ts_Numbers_1a": true,
	"Overworld_guide_icons_01": true,
}

## Tilesets that swap their picture while the game runs (background_assign), with the
## pictures in order: the overworld's water (Overworld_Step.gml:643-657) and the two of
## tile_data_init_1.gml, 8 steps each.
const LIVE := {
	"ts_OverworldAnim01": ["ts_OverworldAnim01_00", "ts_OverworldAnim01_01",
		"ts_OverworldAnim01_02", "ts_OverworldAnim01_03"],
	"ts_Animation0301": ["ts_Animation030101", "ts_Animation030102", "ts_Animation030103"],
	"ts_Animation0401": ["ts_Animation030101", "ts_Animation030102", "ts_Animation030103",
		"ts_Animation030102"],
}

static var _live := {}        # name -> [its texture, the picture shown]
static var scene_set: TileSet
static var ow_set: TileSet
static var _scene_ids := {}   # png basename -> source_id
static var _ow_ids := {}
static var missing := {}      # tsx name -> use count (resolve failures)

static func build() -> void:
	if scene_set != null:
		return
	scene_set = TileSet.new()
	scene_set.tile_size = Vector2i(SCENE_TILE, SCENE_TILE)
	ow_set = TileSet.new()
	ow_set.tile_size = Vector2i(OW_TILE, OW_TILE)

	# Load names from a manifest (DirAccess can't enumerate res:// PNGs in an
	# exported PCK — the sources become .ctex; load() by .png path still remaps).
	var names: Array[String] = []
	var mf := ModFiles.open("res://data/tilesets_manifest.json")
	if mf != null:
		for n in JSON.parse_string(mf.get_as_text()):
			names.append(str(n))
	else:
		var dir := DirAccess.open(TILESET_DIR)   # editor fallback
		if dir != null:
			for f in dir.get_files():
				if f.ends_with(".png"):
					names.append(f.get_basename())
	for n in ModFiles.pictures_in(TILESET_DIR):  # also those the program does not have
		if not names.has(n):
			names.append(n)
	names.sort()

	for name in names:
		var tex: Texture2D = load(TILESET_DIR + "/" + name + ".png")
		if tex == null:
			push_warning("TileDB: failed to load " + name)
			continue
		if LIVE.has(name):
			tex = ImageTexture.create_from_image(_picture(name))
			_live[name] = [tex, -1]
		var w := tex.get_width()
		# 128x128 -> scene bank (8px). 256x256 -> overworld bank (16px).
		# background_0 (8x8 single tile) -> scene bank with 1 tile.
		if w >= 256:
			_ow_ids[name] = _add_source(ow_set, tex, OW_TILE, LIVE.has(name))
		else:
			_scene_ids[name] = _add_source(scene_set, tex, SCENE_TILE, LIVE.has(name))
	for file in custom_dungeons():
		_scene_ids[file.get_file()] = _add_source(scene_set, _custom[file], SCENE_TILE)


## g_Create.gml:711-751: up to four pictures of dungeon tiles in custom_dungeon_graphics, for the randomizer
## (rando_gen.gd randomize_dungeon_tilesets). Each has 16 x 16 tiles in the colours of the built-in ones.
const CUSTOM_DUNGEON_DIR := "custom_dungeon_graphics"
static var _custom := {}      # file -> its texture

static func custom_dungeons() -> Array:
	if _custom.is_empty():
		for file in ModFiles.custom_files(CUSTOM_DUNGEON_DIR, ["png"], 4):
			var img := ModLoader.picture(file)
			if img == null:
				ModFiles.say("%s is damaged and not used" % file)
				continue
			var sheet := Image.create(16 * SCENE_TILE, 16 * SCENE_TILE, false, Image.FORMAT_RGBA8)
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
			_custom[file] = ImageTexture.create_from_image(sheet)
	return _custom.keys()


static func has_scene_tileset(name: String) -> bool:
	build()
	return _scene_ids.has(name)


static func _picture(name: String) -> Image:
	var img: Image = (load(TILESET_DIR + "/" + name + ".png") as Texture2D).get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img


## background_assign(tileset, its picture number `at`)
static func assign(name: String, at: int) -> void:
	build()
	if _live.has(name) and _live[name][1] != at:
		_live[name][1] = at
		(_live[name][0] as ImageTexture).update(_picture(LIVE[name][at]))


static func _add_source(tset: TileSet, tex: Texture2D, tile_px: int, live := false) -> int:
	var src := TileSetAtlasSource.new()
	# without padding the source draws `tex` itself, so that assign() shows at once
	src.use_texture_padding = not live
	src.texture = tex
	src.texture_region_size = Vector2i(tile_px, tile_px)
	var cols := tex.get_width() / tile_px
	var rows := tex.get_height() / tile_px
	for ty in rows:
		for tx in cols:
			src.create_tile(Vector2i(tx, ty))
	return tset.add_source(src)

## Resolve a tsx basename to [source_id, cols] in the given mode.
## Returns source_id -1 when the bank is data-only or unavailable.
static func resolve(tsx_name: String, overworld: bool) -> Array:
	if SKIP.has(tsx_name):
		return [-1, 16]
	var name: String = ALIASES.get(tsx_name, tsx_name)
	var ids := _ow_ids if overworld else _scene_ids
	if not ids.has(name):
		missing[tsx_name] = int(missing.get(tsx_name, 0)) + 1
		return [-1, 16]
	var tset := ow_set if overworld else scene_set
	var sid: int = ids[name]
	var src := tset.get_source(sid) as TileSetAtlasSource
	var cols: int = src.texture.get_width() / int(tset.tile_size.x)
	return [sid, cols]
