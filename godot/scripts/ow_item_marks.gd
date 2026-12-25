class_name OWItemMarks
extends Node2D
## The overworld's item marks: what the two maps show, in every file
## (Overworld_Room_Start.gml:128-216, Overworld_udp.gml:195-292, Overworld_Draw.gml:150-180), and
## MARK ITEM LOCATIONS with shuffled items (:219-290 / :381-463 / :310-336).

## data_spawn.gml numbers the pieces and dolls in the order RoomData_Create.gml:1383-1529 makes
## the rooms; the first piece is that of the container after the ones at the start.
const AREAS := ["_WestA_", "_EastA_", "_DthMt_", "_MazIs_", "_PalcA_", "_PalcB_", "_PalcC_",
	"_PalcD_", "_PalcE_", "_PalcF_", "_PalcG_", "_PalcH_", "_TownA_", "_TownB_"]
const TYPES := {"ItmB0": "_HEART", "ItmB1": "_MAGIC", "ItmG0": "_1UP"}
const PIECES_PER := 3                    # f.CONT_PIECE_PER_HP / _MP
const SPR := "res://assets/sprites_all/%s/%s_0.png"
const ITEM := "res://assets/items/%s_0.png"

static var _places := {}                 # spawn datakey -> [room, spawn_i]
static var _vanilla: Array = []          # [[item id, type, spawn datakey, map, quests], ...]
static var _rooms := {}                  # room -> [clm, row]
static var _default_cell := Vector2i.ZERO

var maps: Array = []                     # TreasureMaps_dg: [[type, cell], ...] in drawing order
var marks: Array = []                    # [[cell, acquired, class, all, taken, varied], ...]
var top: Node2D                          # the check marks, over Link and the encounters


static func _load(db: Dictionary) -> void:
	if not _places.is_empty():
		return
	var table: Dictionary = JSON.parse_string(
		ModFiles.text("res://data/ow_exit_table.json"))
	_rooms = table.rooms
	# "a default owrc right outside North Castle so errors are obvious" (:185-190)
	_default_cell = Vector2i(int(table.north_palace[0]) + 8, int(table.north_palace[1]) - 4)
	var names: Array = db.rooms.keys()
	names.sort_custom(func(a, b): return _room_order(a) < _room_order(b))
	var count := {"_HEART": 0, "_MAGIC": 0, "_1UP": 0, "_Kakusu": 0}
	for rm in names:
		var entry: Dictionary = db.rooms[rm]
		var rows: Array = entry.get("spawns", db.tiles.get(entry.tile, {}).get("spawns", []))
		var prio := 0
		for i in rows.size():
			var s: Dictionary = rows[i]
			if RandoData.spawn_class(s) != "PRIO":
				continue
			var dk := "%s_PRIO%02X" % [rm, prio]
			prio += 1
			var map := int(s.get("treasure_map", 0))
			var quests := str(s.get("quest", "0102"))
			_places[dk] = [rm, i + 1]
			var type: String = "_Kakusu" if str(s.obj).begins_with("Kakusu") \
				else TYPES.get(s.obj, "")
			if map == 0 or type == "":
				continue
			var n: int = count[type]
			count[type] += 1
			var id := "%s%02X" % [type, n + 1]
			if type in ["_HEART", "_MAGIC"]:
				@warning_ignore("integer_division")
				id = "%s%02X%02X" % [type, RandoGen.CONT_MIN + n / PIECES_PER + 1,
					n % PIECES_PER + 1]
			_vanilla.append([id, type, dk, map, quests])


static func _room_order(rm: String) -> int:
	return (AREAS.find(rm.substr(0, 7)) << 8) + rm.substr(7).hex_to_int()


## g.dm_rm `_OWRC`, or where the randomizer put the room; (-1,-1) without one.
static func room_cell(rm: String) -> Vector2i:
	var moved = RandoData.rd(rm + "_OWRC")
	if moved != null:
		return Vector2i(int(moved) & 255, int(moved) >> 8)
	var at = _rooms.get(rm)
	return Vector2i(int(at[0]), int(at[1])) if at != null else Vector2i(-1, -1)


## item_acquired.gml; what has no bit of its own is kept by the place it lay at.
static func _acquired(id: String, dk: String) -> bool:
	var piece := id.begins_with("_HEART") or id.begins_with("_MAGIC")
	if piece and id.substr(6, 2).hex_to_int() <= _start_containers(id):
		return true
	if not (piece or _class_of(id) != "" or id.begins_with("_1UP")):
		return RandoData.item_acquired(id)
	var place: Array = _places.get(dk, [])
	return SaveGame.is_consumed(place[0], place[1]) \
		or (id.begins_with("_1UP") and SaveGame.start_doll(id))


## The containers a file started with have their pieces: FileSelect_register_file.gml:109-136,
## for a file with one of the settings of :12-36, which these four are not among.
static func _start_containers(id: String) -> int:
	for k in SaveGame.file_settings:
		if str(k).begins_with("_Randomize_") and int(SaveGame.file_settings[k]) != 0 \
				and not k in ["_Randomize_Enemy_Difficulty", "_Randomize_Key_Locations",
				"_Randomize_Scene", "_Randomize_Overworld_Biome"]:
			return SaveGame.setting(
				"_File_Start_Container_" + ("HP" if id.begins_with("_HEART") else "MP"))
	return 0


static func _class_of(id: String) -> String:
	return "_PBAG" if id.begins_with("_PBAG") else "_KEY" if id.begins_with("_KEY") else ""


## [item id, spawn datakey] of every shuffled place that has one
static func _locations() -> Array:
	var out := []
	for i in range(1, int(RandoData.rd("_Total_Location_Count", 0)) + 1):
		var id := str(RandoData.rd("_Location%02X_Item_ID_Randomized" % i, ""))
		var dk := str(RandoData.rd("_Location%02X_Spawn_Datakey" % i, ""))
		if id != "" and _places.has(dk):
			out.append([id, dk])
	return out


func _init() -> void:
	z_index = 48                         # after the boots' sparkle, before the bait (:150)
	top = Node2D.new()
	top.z_as_relative = false
	top.z_index = 60
	top.draw.connect(_draw_marks)
	add_child(top)


## Overworld_Room_Start.gml: both lists are made on entry and stand for the visit.
## `db` = data/spawns.json
func setup(db: Dictionary) -> void:
	maps = []
	marks = []
	_load(db)
	_setup_maps()
	if SaveGame.setting("_Randomize_Item_Locations"):
		_setup_marks()


func _setup_maps() -> void:
	var have := int(RandoData.item_acquired("_MAP1")) \
		| (int(RandoData.item_acquired("_MAP2")) << 1)
	if have == 0:
		return
	var items := SaveGame.setting("_Randomize_Item_Locations") != 0
	var at := {}
	for l in _locations():
		at[l[0]] = l[1]
	var list: Array = []
	for v in _vanilla:
		var dk: String = v[2]
		if items and v[1] != "_Kakusu":
			dk = at.get(v[0], "")
		list.append([v[0], v[1], dk, v[3], v[4]])
	if SaveGame.setting("_Randomize_Key_Locations") and RandoData.state("map_keys"):
		for id in at:
			if id.begins_with("_KEY"):
				list.append([id, "_KEY", at[id], 1 if id.substr(4, 2).hex_to_int() <= 3 else 2,
					"0102"])
	# RoomData_Create.gml:1541-1575: Kakusu, pieces, dolls, keys, each by name; the entry and
	# the draw both run backwards, so they are drawn in this order
	var rank := {"_Kakusu": 0, "_HEART": 1, "_MAGIC": 1, "_1UP": 2, "_KEY": 3}
	list.sort_custom(func(a, b): return [rank[a[1]], a[0]] < [rank[b[1]], b[0]])
	for v in list:
		if have & int(v[3]) == 0 or v[2] == "" \
				or not str(v[4]).contains("%02X" % SaveGame.quest_num):
			continue
		var place: Array = _places[v[2]]
		if SaveGame.kakusu_defeated(place[0], place[1]) if v[1] == "_Kakusu" \
				else _acquired(v[0], v[2]):
			continue
		var cell := room_cell(place[0])
		maps.append([v[1], cell if cell.x >= 0 else _default_cell])


func _setup_marks() -> void:
	var all := {}
	var taken := {}
	var classes := {}
	for l in _locations():
		var c := _class_of(l[0])
		if (c == "_PBAG" and not SaveGame.setting("_Randomize_PBAG_Locations")) \
				or (c == "_KEY" and not SaveGame.setting("_Randomize_Key_Locations")):
			continue
		var cell := room_cell(_places[l[1]][0])
		if cell.x < 0:
			continue
		var got := _acquired(l[0], l[1])
		all[cell] = int(all.get(cell, 0)) + 1
		taken[cell] = int(taken.get(cell, 0)) + int(got)
		classes.get_or_add(cell, {})[c] = true
		marks.append([cell, got, c])
	for m in marks:
		m.append_array([all[m[0]], taken[m[0]], classes[m[0]].size() > 1])


func tick() -> void:
	queue_redraw()
	top.queue_redraw()


func _in_view(cell: Vector2i) -> bool:
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	return cam == null or Rect2(cam.get_screen_center_position() - Vector2(240, 135),
		Vector2(480, 270)).intersects(Rect2(cell * 16, Vector2(16, 16)))


## The pictures of a marker, the lower first: [path, palette, offset from the cell's middle]
static func map_pictures(type: String) -> Array:
	var slow := GameObj.gcounter1 & 16 != 0
	match type:
		"_Kakusu":
			var s := "spr_Slime_Small_1a_1" if slow else "spr_Slime_Small_1b_1"
			return [[SPR % [s, s], "ORG", Vector2(-8, -12)]]
		"_HEART":
			var h := "spr_Heart_1a" if GameObj.gcounter0 & 40 == 40 else "spr_Heart_1b"
			return [[SPR % [h, h], "RED", Vector2(-4, -4)]]
		"_MAGIC":
			var l := "spr_Bottle_6a_Liquid_1" + "abc"[ItemPickup.bubbling_frame(GameObj.gcounter0)]
			return [[ITEM % l, "ORG", Vector2(-4, -9)],
				[ITEM % "spr_Bottle_6a", "ORG", Vector2(-4, -9)]]
		"_1UP":
			return [[SPR % ["spr_Item_LifeDoll_1a", "spr_Item_LifeDoll_1a"] if slow
				else ITEM % "spr_Item_LifeDoll_1b", "PC", Vector2(-4, -8)]]
	return [[ITEM % "spr_Item_Key_2a", "ORG", Vector2(-4, -8)]]


func _draw() -> void:
	for m in maps:
		if not _in_view(m[1]):
			continue
		for p in map_pictures(m[0]):
			var pal: Array = Array(Player.palette_colors(0, false)) if p[1] == "PC" \
				else Palette.mob_colors(p[1], false).map(func(c): return Color(str(c)))
			draw_texture(Palette.recolored(p[0], pal.slice(0, 4)),
				Vector2(m[1] * 16 + Vector2i(8, 8)) + p[2])


## The check mark of a place, or "" (Overworld_udp.gml:383-440)
static func mark_picture(m: Array) -> String:
	var st := RandoData.state("marks")
	if st == 0 or GameObj.gcounter1 & 64 == 0 or not (st == 2 or m[1]):
		return ""
	if m[4] < m[3]:
		return "spr_CheckMark2_0"
	return "spr_CheckMark2_%d" % (4 if m[5] else {"_PBAG": 3, "_KEY": 2}.get(m[2], 1))


static func mark_text(m: Array) -> String:
	if RandoData.state("marks") == 2 or (m[3] > 1 and m[4]):
		return "%d/%d" % [m[4], m[3]]
	return ""


func _draw_marks() -> void:
	for m in marks:
		var s := mark_picture(m)
		if s == "" or not _in_view(m[0]):
			continue
		var at: Vector2i = m[0] * 16 + Vector2i(8, 8)
		top.draw_texture(load(SPR % [s, s]), Vector2(at) - Vector2(8, 9))
		var text := mark_text(m)
		if text != "":
			UIFont.draw_small(top, at.x - (text.length() * 6 >> 1), at.y + 5, text,
				Color.WHITE, 3)
