class_name PCSkins
## The GM PC skin registry (OPTIONS PARITY Phase C, notes/OPTIONS_PARITY_PLAN.md).
##
## GM's PC is ALWAYS drawn through a skin spritesheet (PC_draw.gml:57 ->
## draw_pc_skin): 44 built-in skins registered in PC_init.gml:73-116 (that call
## order IS the OptionsMenu cycle order, idx 0 = Link = PCSkin_DEFAULT_SPRITE).
## Each sheet = 16 columns (behavior poses) x 7 rows of 64x64 cells; rows
## Shield01=0 Shield02=1 Body01=2 Body02=3 Sword01=4 Sword02=5 (PC_init:43-71).
## Sheets + data/pc_skins.json come from scripts/extract_pc_skins.py; the art
## keeps the GM master palette colors (W/R/B/G/Y, some of it K), which the PC
## palette shader swaps as GM's PI_PC1 pal-swap does.
##
## The current skin persists as prefs `_PC_Sprite_Set` (save_game_pref.gml:10,
## loaded/clamped like PC_init.gml:146-163). An adventure has one of its own: OWN_FILE.
##
## SUPERSEDED: "built-in skins define NO per-skin palette (all 44 PC_init calls
## pass 3 args)". The calls pass none, but p_Draw_1.gml:72-138 reads three from
## each sheet on the first frame -- see palette().

const REGISTRY_PATH := "res://data/pc_skins.json"
const SHEET_DIR := "res://assets/pc_skins/"
const CELL := 64
const COLS := 16

static var current := 0            # dm_skins "_Current_Idx"
static var _reg: Array = []
static var _tex := {}
static var _pals := {}             # [skin, tier] -> its W R B

## Custom skin folder (PC_init.gml:118-145): up to 4 user images from
## `custom_playercharacter_graphics/` next to the game (the GM working dir;
## editor runs use the project dir). Filename `Char_Creator.png` splits on the
## FIRST underscore into name + creator; the image is a sheet of 16 rows of its
## own order (`_source_is_file`), which from_file() puts into the order of the
## built-in ones, so that nothing else has to know. The folder is auto-
## created in EXPORTED builds only (GM directory_create at boot; the editor/
## probe run skips creation to keep the repo clean -- recorded deviation).
const CUSTOM_DIR_NAME := "custom_playercharacter_graphics"
const CUSTOM_MAX := 4              # PC_init.gml:129 `_i < 4`
static var _custom_scanned := false


## The preferences are the same for all adventures and keep the skin by its number, which in an adventure with skins of its own is that of
## one the original does not have. So they keep the original's, and each adventure (--mod) remembers the one that was chosen in it
## beside its saves: {"skin": the name of the picture, as the folder can change, or the number of one that comes with the game,
## "from": the folder of the adventure it lies in, as two that run together can have pictures of the same name}
const OWN_FILE := "skin.json"
static var _of_original := 0       # `_PC_Sprite_Set` while an adventure runs


## `n` = `_PC_Sprite_Set`. An adventure in which none was chosen yet, or whose picture is gone, has the skin of the original.
static func from_prefs(n: int) -> void:
	current = clampi(n, 0, maxi(0, count() - 1))                # PC_init.gml:156-159
	if ModInfo.names.is_empty():
		return
	_of_original = n
	var file := SaveGame.read_json(SaveGame.dir + OWN_FILE)
	var own = file.get("skin")
	var found := -1
	for i in count():
		var custom: bool = _reg[i].get("custom", false)
		if str(_reg[i].path).get_file() == str(own) if custom else own is float and int(own) == i:
			if found < 0 or _from(_reg[i]) == str(file.get("from")):      # without "from", or if it is gone: the first one
				found = i
	if found >= 0:
		current = found


## The folder that has the folder with this picture in it
static func _from(r: Dictionary) -> String:
	return str(r.path).get_base_dir().get_base_dir().get_file()


static func to_prefs() -> int:
	return current if ModInfo.names.is_empty() else _of_original


## The player has chosen `current`.
static func remember() -> void:
	if ModInfo.names.is_empty() or count() == 0:                # an adventure can have an empty list of skins
		return
	var r: Dictionary = _registry()[current]
	var own := {"skin": str(r.path).get_file(), "from": _from(r)} if r.get("custom", false) else {"skin": current}
	if not SaveGame._write(SaveGame.dir + OWN_FILE, JSON.stringify(own).to_utf8_buffer(), false, false):
		push_error("%s could not be written" % (SaveGame.dir + OWN_FILE))   # no notice: no game is lost


static func _custom_dir() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://").path_join(CUSTOM_DIR_NAME)
	return ModInfo.beside().path_join(CUSTOM_DIR_NAME)


static func _scan_custom(dir := _custom_dir()) -> void:
	_custom_scanned = true
	if not DirAccess.dir_exists_absolute(dir):
		if not OS.has_feature("editor"):
			DirAccess.make_dir_recursive_absolute(dir)   # PC_init:120-123
		return
	var count_added := _reg.filter(func(r: Dictionary) -> bool: return r.get("custom", false)).size()
	for fn in DirAccess.get_files_at(dir):
		if count_added >= CUSTOM_MAX:
			break
		var ext := fn.get_extension().to_lower()
		if ext not in ["png", "jpg", "jpeg", "gif"]:
			continue                                     # PC_init:132
		if ext == "gif":
			continue   # Godot can't load GIF; GM accepts it (recorded deviation)
		var base := fn.get_basename()
		var path := dir.path_join(fn)
		if Image.load_from_file(path) == null:
			continue                                     # no picture in it: not in the list
		var pos := base.find("_")                        # FIRST underscore
		var cname := base.substr(0, pos) if pos > 0 else base
		var creat := base.substr(pos + 1) if pos > 0 else ""
		_reg.append({"name": cname.to_upper(), "creator": creat.to_upper(),
			"custom": true, "path": path})
		count_added += 1


static func _registry() -> Array:
	if _reg.is_empty():
		var f := ModFiles.open(REGISTRY_PATH)
		if f != null:
			var data = JSON.parse_string(f.get_as_text())
			if data is Dictionary:
				_reg = data.get("skins", [])
		if not _reg.is_empty() and not _custom_scanned:
			_scan_custom()                               # append after the 44
			for root in ModFiles.roots:                  # and those of a --mods= folder
				var dir := root.path_join(CUSTOM_DIR_NAME)
				if dir != _custom_dir() and DirAccess.dir_exists_absolute(dir):
					_scan_custom(dir)
	return _reg


static func count() -> int:
	return _registry().size()


static func skin_name(idx: int) -> String:
	var r := _registry()
	return str(r[idx].get("name", "?")) if idx >= 0 and idx < r.size() else "?"


static func creator(idx: int) -> String:
	var r := _registry()
	return str(r[idx].get("creator", "?")) if idx >= 0 and idx < r.size() else "?"


static func texture(idx: int = -1) -> Texture2D:
	if idx < 0:
		idx = current
	if not _tex.has(idx):
		var r := _registry()
		if idx >= 0 and idx < r.size() and r[idx].get("custom", false):
			# file-backed custom skin (GM sprite_add): res:// load can't read
			# external files, so decode the image directly
			var img := Image.load_from_file(str(r[idx].get("path", "")))
			# damaged or gone since the scan: Link's own sheet
			_tex[idx] = ImageTexture.create_from_image(from_file(img)) if img != null else texture(0)
		else:
			_tex[idx] = load(SHEET_DIR + "skin_%02d.png" % idx)
	return _tex[idx]


## A sheet from a file in the rows of the built-in ones. draw_pc_skin.gml:77-116: shield 0 and 1,
## body 2 with 4 always over it, in the costume body 3 with head 5 or 6 over it (built-in: row 3,
## 5 and 10 columns on), sword 8 and 9 in its own colours; Overworld_udp.gml:17 the walker 14;
## p_Draw_1.gml:96 its palettes in row 15, column 15.
static func from_file(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var out := Image.create(COLS * CELL, 7 * CELL, false, Image.FORMAT_RGBA8)
	for r in [[0, 0, 0, COLS], [1, 0, 1, COLS], [2, 0, 2, COLS], [4, 0, 2, COLS], [3, 0, 3, 5],
			[5, 5, 3, 5], [6, 10, 3, 5], [8, 0, 4, COLS], [9, 0, 5, COLS], [14, 0, 6, COLS]]:
		out.blend_rect(img, Rect2i(0, r[0] * CELL, r[3] * CELL, CELL), Vector2i(r[1], r[2]) * CELL)
	out.blend_rect(img, Rect2i(15 * CELL, 15 * CELL, CELL, CELL), Vector2i(15, 3) * CELL)
	# The sword is drawn after pal_swap_reset, but the port draws the sheet through one shader,
	# which swaps what is nearer than 0.0037 to a base colour. 3/255 beside it nothing is
	# swapped; for black the next one, #010101, will do.
	var bases := Player.base_colors()
	for y in range(4 * CELL, 6 * CELL):
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			if c.a == 0.0:
				continue
			for b in bases:
				if Vector3(c.r - b.r, c.g - b.g, c.b - b.b).length() < 0.0037:
					out.set_pixel(x, y, Color(b.r, b.g, b.b + (3 if b.b8 == 0 else -3) / 255.0, c.a)
						if b.r + b.g + b.b > 0.0 else Color(Color("#010101"), c.a))
					break
	return out


## The W, R and B of tunic `tier` 0-2 of a skin, which its sheet carries in the cell of row 3,
## column 15 (p_Draw_1.gml:72-138: three across, 4 px apart, and three down, 5 px apart).
static func palette(idx: int, tier: int) -> Array:
	if not _pals.has([idx, tier]):
		_pals[[idx, tier]] = [0, 4, 8].map(func(x): return _cell_color(idx, x, tier * 5))
	return _pals[[idx, tier]]


## All skins are drawn on one surface without clearing it: what is clear in one sheet shows the
## skin before it, at first black.
static func _cell_color(idx: int, x: int, y: int) -> Color:
	var c := Color(0, 0, 0, 0)
	var tex := texture(idx)
	if tex != null:
		c = tex.get_image().get_pixel(15 * CELL + x, 3 * CELL + y)
	if c.a < 1.0:
		c = (_cell_color(idx - 1, x, y) if idx > 0 else Color.BLACK).blend(c)
	return c


## Cycle (OptionsMenu_Main_update:233-255): wrap over _Set_Count.
static func cycle(dir: int) -> void:
	var n := count()
	if n > 1:
		current = posmod(current + dir, n)


## GM cell rows for the composite draw (draw_pc_skin.gml:44-64):
## shield = _Row_Shield(1 + sign(items & 4096)), body = _Row_Body01,
## sword = _Row_Sword(1 + sign(items & 32768)).
static func rows_for(items: int) -> Array:
	return [1 if (items & 4096) else 0, 2, 5 if (items & 32768) else 4]
