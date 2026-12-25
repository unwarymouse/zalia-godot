class_name Palette
## ZALiA per-scene palette system, ported from the decompiled GML
## (get_palette_via_file_data + scene_enter_add_tiles + update_scene_palette).
##
## Each map's `palette` tile layer embeds a color TABLE: 4 background palettes
## (columns) x 8 color slots (rows, order "WRBGYMKC"). Tile art is painted in
## the 8 BASE colors; each drawn layer names its palette ("BG02" + "01" ->
## palette column 0) and optionally a slot permutation ("PERMUT_..").
## Rendering swaps base colors -> palette colors in a canvas_item shader.

const SHADER_SRC := """
shader_type canvas_item;
// vec4 arrays: vec3[] uniform packing is unreliable on gl_compatibility.
uniform vec4 c_from[8];
uniform vec4 c_to[8];
// Fragment COLOR arrives pre-multiplied by the texture sample, so capture the
// pure vertex modulate here and compose the output ourselves.
varying vec4 v_mod;
void vertex() {
	v_mod = COLOR;
}
void fragment() {
	vec4 s = texture(TEXTURE, UV);
	for (int i = 0; i < 8; i++) {
		// equal, as in shd_pal_swapper: less than one step of 255 (0.0039), but more than
		// Player.base_colors() puts its black below zero (0.0035)
		if (distance(s.rgb, c_from[i].rgb) < 0.0037) {
			s.rgb = c_to[i].rgb;
			break;
		}
	}
	COLOR = s * v_mod;
}
"""

static var _cfg: Dictionary = {}
static var _shader: Shader


## The one shader behind every palette material. A Shader object of its own is built by the engine
## when something is first drawn with it (shader_gles3.h:189), which holds that picture back.
static func swap_shader() -> Shader:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER_SRC
	return _shader


static func _config() -> Dictionary:
	if _cfg.is_empty():
		var f := ModFiles.open("res://data/palettes.json")
		_cfg = JSON.parse_string(f.get_as_text())
	return _cfg


## Dark-room palettes (data/dark_palettes.json, extract_dark_palettes.py —
## LIGHTING_DARK_ROOMS_PLAN §4a): fixed GM constants per dark class ×
## brightness (p_init _RM_PAL_00..13).
static var _dark_db: Dictionary = {}
static var _dark_layer_mats: Dictionary = {}


static func dark_db() -> Dictionary:
	if _dark_db.is_empty():
		var f := ModFiles.open("res://data/dark_palettes.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if typeof(d) == TYPE_DICTIONARY:
				_dark_db = d
	return _dark_db


## Dark tile-layer material: the class×brightness dark BGR table remapped by
## the layer's palette column + order (same semantics as layer_material).
static func dark_layer_material(dclass: int, level: int, pi: int, order: String) -> ShaderMaterial:
	var key := "%d_%d_%d_%s" % [dclass, level, pi, order]
	if not _dark_layer_mats.has(key):
		var db := dark_db()
		var cls: Dictionary = db.get("classes", {}).get(str(dclass), {})
		var pals: Array = cls.get(str(level), {}).get("bgr", [])
		if pals.is_empty():
			return null
		var table := []
		for p in pals:
			var row := []
			for c in p:
				row.append(Color(str(c)))
			table.append(row)
		_dark_layer_mats[key] = layer_material(table, pi, order)
	return _dark_layer_mats[key]


## Dark mob palette colors (8 hex strings) for class-independent enemy dims
## (_MOB00 silhouettes at brightness 0, _MOB01-04 at 1).
static func dark_mob_colors(level: int, idx: String) -> Array:
	return dark_db().get("mob_dark_b%d" % clampi(level, 0, 1), {}).get(idx, [])


## The room's enemy palettes, W R B G per "ORG" / "RED" / "BLU" / "PUR" (p_Room_Start.gml,
## then every change_pal). Empty while no room is up: the plain sets below count.
static var room_mob := {}
static var _room_mats := {}        # row + dark level -> [idx, level, the material all share]


## PAL_MOB_SET1..5 and the others are built from these (p_init.gml:767-797, C_* colours).
const MOB_ORG1: Array[String] = ["#FCFCFC", "#FC9838", "#D82800", "#010101"]
const MOB_RED1: Array[String] = ["#FCFCFC", "#D82800", "#010101", "#010101"]
const MOB_RED2: Array[String] = ["#FCFCFC", "#D82800", "#7C0800", "#010101"]
const MOB_BLU1: Array[String] = ["#FCFCFC", "#00E8D8", "#183C5C", "#010101"]
const MOB_BLU2: Array[String] = ["#FCFCFC", "#3CBCFC", "#0000A8", "#010101"]
const MOB_BLU3: Array[String] = ["#FCFCFC", "#00E8D8", "#0070EC", "#010101"]
const MOB_PUR2: Array[String] = ["#FCFCFC", "#8000F0", "#010101", "#010101"]
const MOB_SET1 := {"ORG": MOB_ORG1, "RED": MOB_RED1, "BLU": MOB_BLU1, "PUR": MOB_PUR2}
const MOB_SET2 := {"ORG": MOB_ORG1, "RED": MOB_RED2, "BLU": MOB_BLU2, "PUR": MOB_PUR2}
const MOB_SET3 := {"ORG": MOB_ORG1, "RED": MOB_RED2, "BLU": MOB_BLU1, "PUR": MOB_PUR2}
const MOB_SET5 := {"ORG": MOB_ORG1, "RED": MOB_RED2, "BLU": MOB_BLU3, "PUR": MOB_PUR2}
const NPC_SET1 := {"ORG": MOB_ORG1, "RED": ["#FCBCB0", "#D82800", "#010101", "#010101"],
	"BLU": ["#FCBCB0", "#2038EC", "#010101", "#010101"],
	"PUR": ["#FCBCB0", "#8000F0", "#010101", "#010101"]}
const NPC_SET2 := {"ORG": MOB_ORG1, "RED": ["#FCBCB0", "#D82800", "#010101", "#010101"],
	"BLU": MOB_BLU1, "PUR": ["#FCBCB0", "#8000F0", "#010101", "#010101"]}
## OW_PAL's (p_init.gml:943-946), its purple row already ENC_PAL (Overworld_Room_Start.gml:55).
const OW_SET := {"ORG": MOB_ORG1, "RED": MOB_RED2, "BLU": MOB_BLU2,
	"PUR": ["#FCFCFC", "#010101", "#010101", "#010101"]}
## dm_scene_palette "_MOB": the rooms with a set of their own (rm_data_init_East_A.gml:1356,
## 1664 and 1749, rm_data_init_Town_A.gml:602-768).
const ROOM_SETS := {"_EastA_51": MOB_SET3, "_EastA_63": NPC_SET1, "_EastA_6B": MOB_SET1, "_TownA_15": MOB_SET5,
	"_TownA_16": MOB_SET5, "_TownA_17": MOB_SET5, "_TownA_19": MOB_SET1}


## p_Room_Start.gml:124-150. `scene` = the room whose tiles are shown.
static func mob_set_for(scene: String, area: String, dungeon: bool) -> Dictionary:
	if ROOM_SETS.has(scene):
		return ROOM_SETS[scene]
	if area == "TownA":
		return NPC_SET1
	if area == "TownB":
		return NPC_SET2
	return MOB_SET2 if dungeon else MOB_SET1


static func set_room_mob(rows: Dictionary) -> void:
	room_mob = rows.duplicate(true)
	_refresh_room_mats()


## change_pal over one enemy palette, from colour `at` on: everything drawn with it follows.
static func change_room_mob(idx: String, cols: Array, at := 0) -> void:
	if not room_mob.has(idx):
		return
	for i in cols.size():
		room_mob[idx][at + i] = cols[i]
	_refresh_room_mats()


static func room_material(idx: String, lvl := -1) -> ShaderMaterial:
	var key := "%s%d" % [idx, lvl]
	if not _room_mats.has(key):
		var none := Color(0, 0, 0, 0)
		var mat := ShaderMaterial.new()
		mat.shader = swap_shader()
		mat.set_shader_parameter("c_from", PackedColorArray([Color.WHITE, Color("#FF0000"),
			Color("#0000FF"), Color("#00FF00"), none, none, none, none]))
		_room_mats[key] = [idx, lvl, mat]
		_refresh_room_mats()
	return _room_mats[key][2]


static func _refresh_room_mats() -> void:
	for r in _room_mats.values():
		var to := PackedColorArray()
		for c in room_mob_colors(r[0], r[1]):
			to.append(Color(str(c)))
		to.resize(8)
		(r[2] as ShaderMaterial).set_shader_parameter("c_to", to)


## A row lit (-1) or in the dark; at brightness 1 the dark white is the lit red
## (update_scene_palette.gml).
static func room_mob_colors(idx: String, lvl: int) -> Array:
	var lit := mob_colors(idx, GameObj.dungeon_scene)
	var dark := dark_mob_colors(lvl, idx).duplicate() if lvl >= 0 else []
	if dark.is_empty():
		return lit
	if lvl == 1:
		dark[0] = lit[1]
	return dark.slice(0, 4)


## The 4 colours (W R B G) of a mob palette row as the live room has it
## (GameObj.apply_mob_palette's choice of set, lit).
static func mob_colors(idx: String, dungeon: bool) -> Array:
	if room_mob.has(idx):
		return room_mob[idx]
	var set_name := "mob_field"
	if dungeon:
		set_name = "mob_dungeon"
	elif GameObj.halloween_town_mob:
		set_name = "mob_halloween"
	elif GameObj.area_prefix == "TownA":
		set_name = "mob_town"
	return _config().get(set_name, {}).get(idx, [])


## Shared MOB palette swap material for non-GameObj drawers (ArenaGate, Torch
## flame, RestoreFairy...). Same WRB->set remap GameObj.apply_mob_palette
## builds; cached per idx+set so callers can share.
static var _mob_mats: Dictionary = {}

## W, R, B, G art -> four given colours.
static func wrbg_material(to: Array) -> ShaderMaterial:
	var key := str(to)
	if not _mob_mats.has(key):
		var none := Color(0, 0, 0, 0)
		var mat := ShaderMaterial.new()
		mat.shader = swap_shader()
		mat.set_shader_parameter("c_from", PackedColorArray([Color.WHITE, Color("#FF0000"),
			Color("#0000FF"), Color("#00FF00"), none, none, none, none]))
		mat.set_shader_parameter("c_to", PackedColorArray(to + [none, none, none, none]))
		_mob_mats[key] = mat
	return _mob_mats[key]


## GO_update_pal_flash.gml: phase 0..3 of `t`, -1 when it has run out.
static func flash_phase(t: int) -> int:
	return (t >> 1) & 3 if t > 0 else -1


## dg_PI_SEQ row 0 (p_init.gml:1053-1056), always lit: Link, then the orange, red and
## blue mob palette.
static func flash_colors(phase: int) -> Array:
	if phase == 0:
		return Array(Player.palette_colors(0, false)).slice(0, 4)
	var to: Array = []
	for c in mob_colors(["", "ORG", "RED", "BLU"][phase], GameObj.dungeon_scene).slice(0, 4):
		to.append(Color(str(c)))
	return to


static func flash_material(phase: int) -> Material:
	var to := flash_colors(phase)
	return wrbg_material(to) if to.size() == 4 else null


## update_EF11.gml:15-18: `on` is drawn with a flash palette in place of its `material`,
## which stays what it is; phase -1 gives it back.
static func flash(on: CanvasItem, phase: int) -> void:
	if phase < 0 and not on.has_meta("pal_flash"):
		return
	var m: Material = flash_material(phase) if phase >= 0 else on.material
	RenderingServer.canvas_item_set_material(on.get_canvas_item(),
		m.get_rid() if m != null else RID())
	if phase >= 0:
		on.set_meta("pal_flash", phase)
	else:
		on.remove_meta("pal_flash")


static func mob_material(idx: String, dungeon: bool = false) -> ShaderMaterial:
	if room_mob.has(idx):
		return room_material(idx)
	var key := idx + ("_d" if dungeon else "_f")
	if not _mob_mats.has(key):
		var cfg := _config()
		var set_name := "mob_dungeon" if dungeon else "mob_field"
		var pal: Array = cfg.get(set_name, {}).get(idx, [])
		if pal.is_empty():
			return null
		var from_arr := PackedColorArray([Color("#FFFFFF"), Color("#FF0000"),
			Color("#0000FF"), Color("#00FF00"),
			Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
		var to_arr := PackedColorArray()
		for c in pal:
			to_arr.append(Color(str(c)))
		while to_arr.size() < 8:
			to_arr.append(Color(0, 0, 0, 0))
		var mat := ShaderMaterial.new()
		mat.shader = swap_shader()
		mat.set_shader_parameter("c_from", from_arr)
		mat.set_shader_parameter("c_to", to_arr)
		_mob_mats[key] = mat
	return _mob_mats[key]


## NPC shade-variant palettes (p_init.gml:776-788). GM authors these as 48-char
## palette strings (build_pal fills 8 WRBGYMKC slots ×6 hex each) and swaps them
## into a room palidx slot via `_Palette` spawn extras / NPC_6 init2 (see npc.gd
## apply_gm_palette). Only the 4 meaningful W/R/B/G base slots differ from the
## fixed mob sets, so — like mob_material — the port maps the 4 base colors
## #FFFFFF/#FF0000/#0000FF/#00FF00 to these. Colors are the C_* constants
## converted byte-order R=lo/G/B=hi (VERIFIED: C_RED3=#D82800 / C_PUR3=#8000F0
## match the extracted mob sets). W=C_RED1 flesh is the NPC skin tone (vs mob
## white). Keyed rows:
##   BLU1 build_pal(C_RED1,C_VLT3,C_BLK1,C_BLK1)  p_init.gml:778  (Bill, East_A:569)
##   PUR1 build_pal(C_RED1,C_PUR3,C_BLK1,C_BLK1)  p_init.gml:780  (Barb, West_A:722)
##   PUR4 build_pal(C_RED1,C_GRY2,C_PUR4,C_BLK1)  p_init.gml:785  (NPC_6 masters, NPC_init2:218)
const NPC_PAL_VARIANTS := {
	"BLU1": ["#FCBCB0", "#2038EC", "#010101", "#010101"],
	"PUR1": ["#FCBCB0", "#8000F0", "#010101", "#010101"],
	"PUR4": ["#FCBCB0", "#A7A9A7", "#44009C", "#010101"],
}

static var _npc_var_mats: Dictionary = {}

## Shared shader material for an NPC shade variant (same W/R/B/G->set remap as
## mob_material, cached per variant key). Returns null for an unknown key.
static func npc_variant_material(variant: String) -> ShaderMaterial:
	if _npc_var_mats.has(variant):
		return _npc_var_mats[variant]
	var pal: Array = NPC_PAL_VARIANTS.get(variant, [])
	if pal.is_empty():
		return null
	var from_arr := PackedColorArray([Color("#FFFFFF"), Color("#FF0000"),
		Color("#0000FF"), Color("#00FF00"),
		Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
	var to_arr := PackedColorArray()
	for c in pal:
		to_arr.append(Color(str(c)))
	while to_arr.size() < 8:
		to_arr.append(Color(0, 0, 0, 0))
	var mat := ShaderMaterial.new()
	mat.shader = swap_shader()
	mat.set_shader_parameter("c_from", from_arr)
	mat.set_shader_parameter("c_to", to_arr)
	_npc_var_mats[variant] = mat
	return mat


static var _baked: Dictionary = {}

## W R B G art drawn once in the given colours (`to` may stop earlier), for nodes that draw
## in more than one palette: a CanvasItem has one material.
static func recolored(path: String, to: Array) -> Texture2D:
	var key := "%s|%s" % [path, to]
	if not _baked.has(key):
		var img: Image = (load(path) as Texture2D).get_image()
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var i := [Color.WHITE, Color("#FF0000"), Color("#0000FF"),
					Color("#00FF00")].find(img.get_pixel(x, y))
				if i >= 0 and i < to.size():
					img.set_pixel(x, y, to[i])
		_baked[key] = ImageTexture.create_from_image(img)
	return _baked[key]


## The menu palettes PI_GUI1 and PI_GUI2 as W R B (p_init.gml:747-748).
const GUI1 := [Color("#FCFCFC"), Color("#D82800"), Color("#2038EC")]
const GUI2 := [Color("#BCBCBC"), Color("#3E3E3E"), Color("#010101")]
const MENU_TILES := "res://assets/tilesets/ts_Menu01.png"      # g.TS_MENU


## The three frame tiles of g.TS_MENU, 0 horizontal, 1 vertical, 2 corner
## (g.dl_MenuFrame_TSRC), drawn one 8x8 cell at a time around `r`.
static func draw_menu_frame(ci: CanvasItem, r: Rect2) -> void:
	var ts := recolored(MENU_TILES, GUI1)
	var clms := int(r.size.x) >> 3
	var rows := int(r.size.y) >> 3
	for i in rows:
		for j in clms:
			var t := int(i == 0 or i == rows - 1) | (int(j == 0 or j == clms - 1) << 1)
			if t != 0:
				ci.draw_texture_rect_region(ts, Rect2(r.position + Vector2(j, i) * 8.0,
					Vector2(8, 8)), Rect2((t - 1) << 3, 16, 8, 8))


## The same in one of the room's enemy palettes.
static func baked_mob_texture(path: String, idx: String) -> Texture2D:
	var to := []
	for c in mob_colors(idx, GameObj.dungeon_scene).slice(0, 4):
		to.append(Color(str(c)))
	return recolored(path, to)


## Parse the map's data-system version from layer names (v3 default).
static func data_system_ver(j: Dictionary) -> int:
	for L in j.get("layers", []):
		var n := str(L.get("name", ""))
		var pos := n.find("v.")
		if (n.contains("tile_data_system") or n.contains("palette-v.")) and pos >= 0:
			return ("0x" + n.substr(pos + 2, 2)).hex_to_int()
	return 3


## Extract the 4x8 color table from the map's `palette` layer.
## Returns Array of 4 palettes; each palette is Array[Color] of 8.
static func scene_table(j: Dictionary) -> Array:
	var cfg := _config()
	var base_order: String = cfg.base_order
	var base_colors: Array = cfg.base_colors
	var ver := data_system_ver(j)
	var pal_layer := {}
	for L in j.get("layers", []):
		if str(L.get("name", "")).contains("palette"):
			pal_layer = L
			break
	var table := []
	var clms := int(j.get("width", 64))
	var data: Array = pal_layer.get("data", [])
	for pj in 4:
		var pal := []
		for k in 8:
			var idx := clms * k + pj + 1
			if ver < 4:
				idx += 1 + clms
			var gid := 0
			if idx < data.size():
				gid = int(data[idx])
			var col: Color
			if gid != 0:
				var tsrc := absi((gid - 1) & 0x3FFFFFFF) & 255
				if ver >= 4:
					var ci := (((tsrc >> 4) & 15) * int(cfg.colorgrid_clms)) + (tsrc & 15)
					var lst: Array = cfg.dl_COLOR01
					col = Color(lst[ci] if ci < lst.size() else "#FF00FF")
				else:
					col = Color(str(cfg.dl_COLOR[tsrc]))
			elif base_order[k] == "G":
				col = Color(str(cfg.slot_default_black))
			else:
				col = Color(str(base_colors[k]))
			pal.append(col)
		table.append(pal)
	return table


## Parse a drawn layer's palette selection from its name.
## Returns {"pi": int 0..3, "order": String 8 chars}.
static func layer_palette(layer_name: String, ver: int) -> Dictionary:
	var cfg := _config()
	var base_order: String = cfg.base_order
	var out := {"pi": 0, "order": base_order}
	var pos := layer_name.find("BG0")
	if pos < 0:
		pos = layer_name.find("FG0")
	if pos >= 0:
		var digits := layer_name.substr(pos + 4, 2)
		var pi := ("0x" + digits).hex_to_int() - 1
		out.pi = posmod(pi, int(cfg.bgr_count))
	var ppos := layer_name.find("PERMUT_")
	if ppos >= 0:
		var rest := layer_name.substr(ppos + 7)
		if ver < 4:
			var num := ("0x" + rest.substr(0, 2)).hex_to_int()
			var key := str(num)
			if cfg.permut_v3.has(key):
				out.order = cfg.permut_v3[key]
		else:
			var order := ""
			for ch in rest:
				if base_order.contains(ch) and order.length() < 8:
					order += ch
			if order.length() > 0:
				while order.length() < 8:
					order += base_order[order.length()]
				out.order = order
	return out


## Build the swap material for a layer: base colors -> permuted palette colors.
## update_scene_palette semantics: slot j receives the palette color at the
## base-order position of order[j].
static func layer_material(table: Array, pi: int, order: String) -> ShaderMaterial:
	var cfg := _config()
	var mat := ShaderMaterial.new()
	mat.shader = swap_shader()
	var from_arr := PackedColorArray()
	for k in 8:
		from_arr.append(Color(str(cfg.base_colors[k])))
	mat.set_shader_parameter("c_from", from_arr)
	repaint(mat, table[clampi(pi, 0, table.size() - 1)], order)
	return mat


## A room palette in another colour order, `mat` in the base order. Not mat.duplicate():
## without a display that clears the parameters of `mat` itself.
static func reordered(mat: ShaderMaterial, order: String) -> ShaderMaterial:
	var new := ShaderMaterial.new()
	new.shader = mat.shader
	new.set_shader_parameter("c_from", mat.get_shader_parameter("c_from"))
	repaint(new, Array(mat.get_shader_parameter("c_to")), order)
	return new


## Puts another palette row into a layer_material; everything drawn with it follows.
static func repaint(mat: ShaderMaterial, pal: Array, order: String) -> void:
	var base_order: String = _config().base_order
	var to_arr := PackedColorArray()
	for k in 8:
		var slot := base_order.find(order[k]) if k < order.length() else k
		to_arr.append(pal[slot if slot >= 0 else k])
	mat.set_shader_parameter("c_to", to_arr)
