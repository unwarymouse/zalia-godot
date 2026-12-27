extends "res://tests/sweep/pass1/base.gd"
## The editor (editor/), used with mouse and keys as a person does it: tiles, entities, doors, new rooms, saving.
## What it writes is then played by the game itself.

var ed: Editor
var place: String
var mod_dir: String
var new_rooms := []


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	mod_dir = place + "/mods/testmod"
	settings()
	new_doors()
	nothing_changed()
	await open_editor()
	await tiles()
	await copying()
	await entities()
	await doors()
	await middle_button_held()
	await doors_at_the_edges()
	await new_doors_over_ground()
	scenery()
	await sizes()
	await upper_page()
	await shared_map()
	await adventure()
	safety()
	ed.queue_free()
	await process_frame
	put_away(place)
	ModFiles.set_roots([])


func put_away(dir: String) -> void:
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(f))
		for d in DirAccess.get_directories_at(dir):
			put_away(dir.path_join(d))
		DirAccess.remove_absolute(dir)


func files(dir: String, at := "") -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir):
		out.append(at + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(files(dir.path_join(d), at + d + "/"))
	return out


func built_in(path: String) -> Variant:
	return JSON.parse_string(ModFiles.read(path))


func saved(rel: String) -> Variant:
	return JSON.parse_string(ModFiles.read(mod_dir.path_join(rel)))


## A map without the folders of its pictures: a saved one has those where Tiled finds them.
func bare(m: Dictionary) -> Dictionary:
	return ModFiles._bare(m)


# ------------------------------------------------------------------ without the window
## Each setting of each entity of the original, put in once more: the row must come out as it was, with its extras
## written as the original writes them.
func settings() -> void:
	EntityBook.load_all()
	var db: Dictionary = built_in(RoomBook.ROOMS)
	var rows := []
	for t in db.tiles:
		rows.append_array(db.tiles[t].spawns)
	for r in db.rooms:
		rows.append_array(db.rooms[r].get("spawns", []))
	var n := 0
	var off := {}
	var unknown := {}
	for row: Dictionary in rows:
		if not EntityBook.kinds.has(row.obj):
			unknown[row.obj] = true
			continue
		for f in row:
			if EntityBook.fields.has(f) and not f in EntityBook.kinds[row.obj].get("hide", []):
				n += 1
				var out := EntityBook.with(EntityBook.with(row, f, null), f, row[f])
				if sorted(out) != sorted(row) and not (row.obj == "NPC_7" and "_Spell_ID0100" in row.extras):
					off["%s.%s" % [row.obj, f]] = [row.get("extras"), out.get("extras")]
		for m in EntityBook.kinds[row.obj].get("marks", []):
			var v = EntityBook.extra(row, m)
			if v != null and sorted(EntityBook.with_extra(EntityBook.with_extra(row, m, 1), m, v)) != sorted(row):
				off["%s.%s" % [row.obj, m]] = [row.get("extras"), EntityBook.with_extra(row, m, v).get("extras")]
	eq("EDIT", "%d settings of %d entities written again: all as in the original" % [n, rows.size()], [off, unknown, n > 1500], [{}, {}, true])
	var moved := 0
	for row: Dictionary in rows:
		if ModProject.as_json(EntityBook.moved(row, EntityBook.place(row))) != row:
			moved += 1
	eq("EDIT", "every entity moved to its own place stays the same", moved, 0)


## The row with its extras in alphabetical order
func sorted(row: Dictionary) -> Dictionary:
	var out := row.duplicate(true)
	if out.has("extras"):
		out.extras.sort_custom(func(a: Variant, b: Variant) -> bool: return str(a) < str(b))
	return out


## A new door has the measures that most of the original's doors of its kind have.
func new_doors() -> void:
	var p := ModProject.new()
	p.open("doors")
	var count := {}
	var same := {}
	for r: String in RoomBook.all(p):
		var m := RoomBook.map(p, r)
		for e: Dictionary in RoomBook.exits(p, r):
			var w := RoomBook.way(e)
			var n := RoomBook.new_exit(p, r, w, Vector2i(int(e.x) + 4, -1))
			count[w] = count.get(w, 0) + 1
			var like := func(keys: Array) -> bool: return keys.all(func(k: String) -> bool: return int(n[k]) == int(e[k]))
			if like.call(["x", "y", "w", "h", "type", "spawn_x"] if w <= RoomBook.Way.RIGHT else (["w", "h", "type"] if w == RoomBook.Way.DOOR else ["w", "h", "y", "type"])):
				same[w] = same.get(w, 0) + 1
	for w in RoomBook.Way.values():
		note("%s: %d of %d as in the original" % [RoomBook.WAYS[w], same.get(w, 0), count.get(w, 0)])
	eq("EDIT", "new edges, doors and lifts: more than half of the original's have exactly these measures",
		[0, 1, 2, 3, 4].map(func(w: int) -> bool: return same.get(w, 0) * 2 > count[w]), [true, true, true, true, true])


## Every map and table read, put back and saved: nothing is written.
func nothing_changed() -> void:
	var p := ModProject.new()
	eq("EDIT", "a new mod", [p.open("empty"), files(place + "/mods/empty")], ["", ["mod.json"]])
	var maps := {}
	for r: String in RoomBook.all(p):
		maps[RoomBook.map_path(RoomBook.tile(p, r))] = true
	var odd := []
	for path: String in maps.keys() + [RoomBook.ROOMS, RoomBook.MUSIC, RoomBook.SKY, RoomBook.NAMES]:
		var d = p.data(path)
		p.put(path, [], d.duplicate(true))
		p._touched[path] = true
		if p.text_of(path) != "" or p.is_mine(path):
			odd.append(path)
	eq("EDIT", "%d maps and the tables put back as they are: no step for undo, nothing to write" % maps.size(), [odd, p.can_undo(), p.unsaved(), maps.size() > 600], [[], false, false, true])
	eq("EDIT", "... and saving writes no file", [p.save(), files(place + "/mods/empty")], ["", ["mod.json"]])
	var room := "_WestA_3"
	var path := RoomBook.map_path(RoomBook.tile(p, room))
	p.put(path, ["layers", 0, "data", 5], 77)
	p.save()
	var with_file := files(place + "/mods/empty")
	p.undo()
	p.save()
	eq("EDIT", "a change taken back after saving: the file is gone again, only its .bak is left",
		[with_file.size(), files(place + "/mods/empty")], [2, ["mod.json", path.trim_prefix("res://data/") + ".bak"]])


# ------------------------------------------------------------------ mouse and keys
func open_editor() -> void:
	ModInfo.edit = true
	ModInfo.edit_name = "testmod"
	get_root().size = Vector2i(1440, 810)
	ed = load("res://editor/editor.tscn").instantiate()
	get_root().add_child(ed)
	await frames(4)
	get_root().size = Vector2i(1440, 810)
	await frames(4)
	ed.view.wall_with = RoomView.Wall.NONE     # these tests compare whole maps; editor_ground.gd has the walls
	eq("EDIT", "the editor opens the mod and a room", [ed.p.name, ed.view.room, get_root().content_scale_mode, ed.p.unsaved()], ["testmod", "_WestA_00", Window.CONTENT_SCALE_MODE_DISABLED, false])


func frames(n := 2) -> void:
	for i in n:
		await process_frame


func button(at: Vector2, down: bool, which := MOUSE_BUTTON_LEFT, twice := false, shift := false) -> void:
	var e := InputEventMouseButton.new()
	e.position = at
	e.global_position = at
	e.button_index = which
	e.pressed = down
	e.double_click = twice
	e.shift_pressed = shift
	get_root().push_input(e)


func move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_root().push_input(e)


## The mouse moves ten pixels to the right with these buttons held
func move_held(at: Vector2, held: int) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.relative = Vector2(10, 0)
	e.button_mask = held
	get_root().push_input(e)


func click(at: Vector2, which := MOUSE_BUTTON_LEFT, shift := false) -> void:
	move(at)
	button(at, true, which, false, shift)
	button(at, false, which)
	await frames()


func drag(from: Vector2, to: Vector2) -> void:
	move(from)
	button(from, true)
	for i in 4:
		move(from.lerp(to, (i + 1) / 4.0))
	button(to, false)
	await frames()


func press(k: Key, ctrl := false) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.ctrl_pressed = ctrl
	e.pressed = true
	get_root().push_input(e)
	await frames()


## The middle of a tile of the room on the screen; the view is moved there if it is not to be seen
func on(c: Vector2i) -> Vector2:
	var v := ed.view
	var at := v.pan + (Vector2(c) + Vector2(0.5, 0.5)) * 8 * v.zoom
	if not Rect2(Vector2.ZERO, v.size).grow(-30).has_point(at):
		v.look_at_px(Vector2(c) * 8)
		at = v.pan + (Vector2(c) + Vector2(0.5, 0.5)) * 8 * v.zoom
	return v.global_position + at


func px(at: Vector2) -> Vector2:
	return on(Vector2i((at / 8).floor())) - Vector2(4, 4) * ed.view.zoom + (at - (at / 8).floor() * 8) * ed.view.zoom


func tab(i: int) -> void:
	ed._tabs.current_tab = i
	await frames()


func map_file(room: String) -> String:
	return RoomBook.map_path(RoomBook.tile(ed.p, room))


# ------------------------------------------------------------------ tiles
func tiles() -> void:
	ed.open_room("_PalcA_3")
	await tab(0)
	var path := map_file("_PalcA_3")
	var want: Dictionary = built_in(path)
	var w := int(want.width)
	var v := ed.view
	var picker: TilePicker = ed._panels[0]
	picker._choose_layer(0)
	var bank: Array = RoomBook.banks(want).filter(func(b: Array) -> bool: return b[1] == picker.set_name_now())[0]
	var o := picker._sheet.global_position + Vector2(8, 8)
	await drag(o + Vector2(32, 16), o + Vector2(48, 32))     # tiles 2..3 of the rows 1 and 2, twice as large
	eq("EDIT", "four tiles taken from the picture", v.brush.parts[-1], [[bank[1], 18, 0], [bank[1], 19, 0], [bank[1], 34, 0], [bank[1], 35, 0]])
	await click(on(Vector2i(6, 12)))
	for i in 4:
		want.layers[0].data[(12 + i / 2) * w + 6 + i % 2] = float(bank[0] + [18, 19, 34, 35][i])
	eq("EDIT", "the brush shows where the next one would go", [v._ghost.get_child_count(), (v._ghost.get_child(0) as TileMapLayer).get_used_cells().size(), v._ghost.position], [1, 4, Vector2(48, 96)])
	eq("EDIT", "a click draws them, all else stays", ed.p.data(path) == want, true)
	eq("EDIT", "... and they are on the screen", v._drawn[0].get_cell_source_id(Vector2i(7, 13)), TileDB.resolve(bank[1], false)[0])
	var one := want.duplicate(true)
	await drag(on(Vector2i(10, 12)), on(Vector2i(15, 12)))
	for c in range(10, 16):
		for r in 2:
			want.layers[0].data[(12 + r) * w + c] = float(bank[0] + 18 + r * 16 + c % 2)
	eq("EDIT", "a stroke puts the pattern side by side", ed.p.data(path) == want, true)
	await press(KEY_Z, true)
	eq("EDIT", "Ctrl+Z takes back the whole stroke", ed.p.data(path) == one, true)
	await press(KEY_Y, true)
	eq("EDIT", "Ctrl+Y brings it again", ed.p.data(path) == want, true)
	await press(KEY_X)
	eq("EDIT", "X turns the brush over", v.brush.parts[-1][0], [bank[1], 19, SceneLoader.FLIP_H])
	await click(on(Vector2i(20, 12)))
	for i in 4:
		want.layers[0].data[(12 + i / 2) * w + 20 + i % 2] = float((bank[0] + [19, 18, 35, 34][i]) | SceneLoader.FLIP_H)
	eq("EDIT", "... and draws it turned over", ed.p.data(path) == want, true)
	await press(KEY_E)
	await click(on(Vector2i(20, 12)))
	want.layers[0].data[12 * w + 20] = 0.0
	eq("EDIT", "E and a click empty one tile", [ed.p.data(path) == want, v._drawn[0].get_cell_source_id(Vector2i(20, 12))], [true, -1])
	await press(KEY_R)
	picker._a = Vector2i(1, 1)
	picker._b = picker._a
	picker._take()
	await drag(on(Vector2i(24, 10)), on(Vector2i(27, 14)))
	for r in range(10, 15):
		for c in range(24, 28):
			want.layers[0].data[r * w + c] = float(bank[0] + 17)
	eq("EDIT", "a box", ed.p.data(path) == want, true)
	await press(KEY_G)
	picker._a = Vector2i(2, 1)
	picker._b = picker._a
	picker._take()
	await click(on(Vector2i(25, 12)))
	for r in range(10, 15):
		for c in range(24, 28):
			want.layers[0].data[r * w + c] = float(bank[0] + 18)
	eq("EDIT", "filling stops where other tiles begin", ed.p.data(path) == want, true)
	# walls
	var s := RoomBook.walls_layer(want)
	picker._choose_layer(s)
	await press(KEY_B)
	picker._wall(2)
	await drag(on(Vector2i(24, 10)), on(Vector2i(27, 10)))
	var marks: int = RoomBook.banks(want).filter(func(b: Array) -> bool: return b[1] == RoomBook.MARKER)[0][0]
	for c in range(24, 28):
		want.layers[s].data[10 * w + c] = float(marks + 2)
	eq("EDIT", "a platform among the walls", [ed.p.data(path) == want, v._walls[10 * w + 25]], [true, 2])
	# another picture
	var foreign: String = picker._names.filter(func(n: String) -> bool: return not RoomBook.banks(want).any(func(b: Array) -> bool: return b[1] == n))[0]
	picker._choose_layer(1)
	picker._set.select(picker._names.find(foreign))
	picker._show_set()
	picker._a = Vector2i(3, 0)
	picker._b = picker._a
	picker._take()
	await click(on(Vector2i(30, 12)))
	var last: Array = RoomBook.banks(want)[-1]
	want.tilesets.append({"firstgid": float(last[0] + 256), "source": "../tiled/%s.tsx" % foreign})
	want.layers[1].data[12 * w + 30] = float(last[0] + 256 + 3)
	eq("EDIT", "a tile of a picture that the room did not have: the picture is added to the map", ed.p.data(path) == want, true)
	await click(on(Vector2i(25, 12)), MOUSE_BUTTON_RIGHT)
	eq("EDIT", "the right button takes the tile and its layer", [v.brush.parts[-1][0], v.layer], [[bank[1], 18, 0], 0])
	eq("EDIT", "the room is marked as changed", [RoomBook.is_mine(ed.p, "_PalcA_3"), RoomBook.is_mine(ed.p, "_PalcA_4"), ed.p.unsaved()], [true, false, true])
	await press(KEY_S, true)
	eq("EDIT", "Ctrl+S: one file, with whole numbers", [files(mod_dir), bare(saved(path.trim_prefix("res://data/"))) == bare(want), "0.0," in ModFiles.read(ed.p.file_of(path)), ed.p.unsaved()],
		[["mod.json", path.trim_prefix("res://data/")], true, false, false])
	eq("EDIT", "... which the game reads", ModFiles.outside(path) == ed.p.file_of(path) and bare(JSON.parse_string(ModFiles.text(path))) == bare(want), true)
	eq("V22", "... and in which Tiled finds the pictures", saved(path.trim_prefix("res://data/")).tilesets.map(func(b: Dictionary) -> String: return b.source),
		want.tilesets.map(func(b: Dictionary) -> String: return "../../../../tiled/" + b.source.get_file()))


func copying() -> void:
	var from := map_file("_PalcA_3")
	var v := ed.view
	await press(KEY_ESCAPE)
	await press(KEY_S)
	await drag(on(Vector2i(24, 19)), on(Vector2i(27, 21)))
	await press(KEY_C, true)
	var m: Dictionary = ed.p.data(from)
	var shown := []                            # the box in every layer that is shown and has a tile there
	for i in m.layers.size():
		if RoomBook.is_drawn(m.layers[i]) or i == RoomBook.walls_layer(m) and v.show_walls:
			var codes := range(12).map(func(n: int) -> Array: return RoomBook.code(RoomBook.banks(m), int(m.layers[i].data[(19 + n / 4) * int(m.width) + 24 + n % 4])))
			if codes.any(func(c: Array) -> bool: return not c.is_empty()):
				shown.append(codes)
	eq("V41", "a copy has all layers", [v.brush.w, v.brush.h, v.brush.parts.values(), shown.size() > 1], [4, 3, shown, true])
	var tiles_here := shown.map(func(codes: Array) -> Array: return codes[0]).filter(func(c: Array) -> bool: return not c.is_empty())
	ed.open_room("_PalcA_8")
	await frames()
	await tab(0)
	await click(on(Vector2i(8, 10)))
	var n: Dictionary = ed.p.data(map_file("_PalcA_8"))
	var found := []
	for l in n.layers:
		if RoomBook.is_drawn(l):
			found.append(RoomBook.code(RoomBook.banks(n), int(l.data[10 * int(n.width) + 8])))
	eq("EDIT", "... and can be put down in another room, whose map numbers its pictures otherwise", [tiles_here.size() > 1, tiles_here.filter(func(c: Array) -> bool: return not c in found)], [true, []])
	await press(KEY_Z, true)
	eq("EDIT", "... and taken back there", ed.p.is_mine(map_file("_PalcA_8")), false)
	await press(KEY_I)
	await click(on(Vector2i(8, 10)))
	eq("EDIT", "another tile is picked", [v.brush.w, v.brush.h], [1, 1])
	await press(KEY_V, true)
	eq("EDIT", "... Paste still has the copy", [v.brush.w, v.brush.h, v.brush.parts.values(), v.tool, ed._status.text], [4, 3, shown, RoomView.Tool.PAINT, "Copied tiles go down with the next click."])
	v.flip(true)
	await press(KEY_V, true)
	eq("EDIT", "... as it was copied, also after it was turned", v.brush.parts.values(), shown)


# ------------------------------------------------------------------ entities
func entities() -> void:
	ed.open_room("_WestA_3")
	await tab(1)
	var v := ed.view
	var panel: EntityPanel = ed._panels[1]
	var before: Array = built_in(RoomBook.ROOMS).tiles[RoomBook.tile(ed.p, "_WestA_3")].spawns
	panel._place(panel._objs.find("Bot_A"))
	var kind := v.placing
	await click(px(Vector2(200, 208)))
	var rows := RoomBook.rows(ed.p, "_WestA_3")
	var a := EntityBook.area(rows[-1])
	eq("EDIT", "a click puts down the chosen kind, its feet at the mouse", [rows.size(), rows[-1].obj, Vector2(a.get_center().x, a.end.y).distance_to(Vector2(200, 208)) <= 6.0, v.sel, v.placing],
		[before.size() + 1, "Bot_A", true, [before.size()] as Array[int], ""])
	eq("V23", "... which is the one that was chosen in the list", kind, "Bot_A")
	await drag(px(a.get_center()), px(a.get_center() + Vector2(48, -16)))
	var moved: Dictionary = RoomBook.rows(ed.p, "_WestA_3")[-1]
	eq("EDIT", "dragging moves it", [int(moved.x) - int(rows[-1].x), int(moved.y) - int(rows[-1].y)], [48, -16])
	await press(KEY_C, true)
	move(px(Vector2(120, 100)))
	await press(KEY_V, true)
	eq("EDIT", "copy and paste", [RoomBook.rows(ed.p, "_WestA_3").size(), v.sel], [before.size() + 2, [before.size() + 1] as Array[int]])
	await press(KEY_DELETE)
	eq("EDIT", "Del", RoomBook.rows(ed.p, "_WestA_3").size(), before.size() + 1)
	for i in 4:
		await press(KEY_Z, true)
	eq("EDIT", "all of it taken back", RoomBook.rows(ed.p, "_WestA_3") == before, true)
	# settings through the panel
	ed.open_room("_TownA_8")
	await frames()
	var town := RoomBook.rows(ed.p, "_TownA_8")
	var who := range(town.size()).filter(func(i: int) -> bool: return town[i].has("dialogue"))[0] as int
	await click(px(EntityBook.area(town[who]).get_center()))
	eq("EDIT", "a click on a person selects them", v.sel, [who] as Array[int])
	panel._put(EntityBook.with(panel._now(), "dialogue", "00_01_"))
	panel._put(EntityBook.with(panel._now(), "pal", "BLU"))
	var row: Dictionary = RoomBook.rows(ed.p, "_TownA_8")[who]
	eq("EDIT", "another text and colour, in both places where the game looks",
		[row.dialogue, row.pal, "_Dialogue00_01_" in row.extras, "_PIBLU" in row.extras, row.extras.size()], ["00_01_", "BLU", true, true, town[who].extras.size()])
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	eq("EDIT", "... and taken back", RoomBook.rows(ed.p, "_TownA_8") == town, true)


# ------------------------------------------------------------------ doors
func doors() -> void:
	ed.open_room("_WestA_3")
	await tab(2)
	var p := ed.p
	var panel: DoorPanel = ed._panels[2]
	var before := RoomBook.exits(p, "_WestA_3").duplicate(true)
	panel.add(RoomBook.Way.DOOR)
	var e: Dictionary = RoomBook.exits(p, "_WestA_3")[-1]
	var m := RoomBook.map(p, "_WestA_3")
	var walls := RoomBook.walls_of(m)
	var ground := int(e.y) + int(e.h)
	eq("EDIT", "a new door stands on the ground, Link before it",
		[e.name, int(e.type), walls[ground * int(m.width) + int(e.x)] != 0, walls[(ground - 1) * int(m.width) + int(e.x)], int(e.spawn_y) + 4 == ground], ["_WestA_300", 16, true, 0, true])
	await drag(px(RoomBook.exit_area(e).get_center()), px(RoomBook.exit_area(e).get_center() + Vector2(24, 0)))
	var e2: Dictionary = RoomBook.exits(p, "_WestA_3")[-1]
	eq("EDIT", "dragged, together with the place where Link arrives", [int(e2.x) - int(e.x), int(e2.spawn_x) - int(e.spawn_x)], [3, 3])
	ed.connecting = "_WestA_300"
	ed.open_room("_WestA_4")
	await frames()
	var other: Dictionary = RoomBook.exits(p, "_WestA_4")[0]
	var other_was := other.duplicate(true)
	await click(px(RoomBook.arrival(other, ed.view._size, RoomBook.view_of(p, "_WestA_4")).get_center()))
	eq("EDIT", "connected by clicking the other one: both lead to each other",
		[RoomBook.find_exit(p, "_WestA_300")[1].goto, RoomBook.find_exit(p, other.name)[1].goto, ed.connecting], [other.name, "_WestA_300", ""])
	ed.open_room("_WestA_3")
	await frames()
	var at := px(RoomBook.exit_area(e2).get_center())
	move(at)
	button(at, true, MOUSE_BUTTON_LEFT, true)
	button(at, false)
	await frames()
	eq("EDIT", "a double click goes through the door", [ed.view.room, ed.view.sel_exit], ["_WestA_4", other.name])
	for i in 3:
		await press(KEY_Z, true)
	eq("EDIT", "all of it taken back", [RoomBook.exits(p, "_WestA_3") == before, RoomBook.exits(p, "_WestA_4")[0] == other_was], [true, true])
	var says := func(door: String) -> String:
		ed.open_room(door.left(-2))
		ed.view.sel_exit = door
		panel.refresh()
		return panel._what.text
	const SHUT := " It is shut: nobody leaves by it, Link can only arrive here."
	eq("E2", "a door of the original that it has shut: nothing is said", SHUT in says.call("_EastA_1D00"), false)
	ed.open_room("_WestA_3")
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"open": 0})
	const BACK := " It is shut: only who came in by it gets out by it."
	eq("F-1", "... an edge that the maker has shut, and by which he comes in", says.call("_WestA_310"), "_WestA_310: Right edge." + BACK)
	await press(KEY_Z, true)
	RoomBook.set_exit(p, "_TownA_1", "_TownA_100", {"open": 0})
	eq("E2", "... a door in the middle: he cannot walk out there", says.call("_TownA_100"), "_TownA_100: Door." + SHUT)
	await press(KEY_Z, true)
	# main.gd _safe_encounter_exit: by the first edge, and nobody comes in there
	RoomBook.set_exit(p, "_WestA_1E", "_WestA_1E20", {"open": 0})
	eq("F-2", "... the first edge of a room for encounters", says.call("_WestA_1E20"), "_WestA_1E20: Left edge. It is shut: Link gets out by it only in a safe encounter.")
	await press(KEY_Z, true)
	RoomBook.set_exit(p, "_WestA_1E", "_WestA_1E10", {"open": 0})
	eq("F-2", "... the other one", says.call("_WestA_1E10"), "_WestA_1E10: Right edge." + SHUT)
	await press(KEY_Z, true)
	eq("E2", "... taken back", says.call("_WestA_310"), "_WestA_310: Right edge")
	# main.gd _set_pc_spawn_xy, EXIT_VERT1: not at the place that is written and drawn
	const ACROSS := " He comes in as far across as he was in the other room, within the width of this door."
	eq("E5", "a way in from above of the kind 4", says.call("_PalcA_580"), "_PalcA_580: Way in from above. Link only arrives here, he never leaves by it." + ACROSS)
	eq("E5", "... of the usual kind", says.call("_EastA_5080"), "_EastA_5080: Way in from above. Link only arrives here, he never leaves by it.")
	ed.open_room("_WestA_4")
	p._redo.clear()


## A window that opens while the middle button is held gets its letting go.
func middle_button_held() -> void:
	var v := ed.view
	var at := v.global_position + v.size / 2
	var pan := v.pan
	button(at, true, MOUSE_BUTTON_MIDDLE)
	move_held(at + Vector2(10, 0), MOUSE_BUTTON_MASK_MIDDLE)
	eq("E3", "the middle button moves the room", [v._drag, v.pan - pan], ["pan", Vector2(10, 0)])
	ed.chooser.ask("", [["a", "b"]], func(_to: String) -> void: pass)
	await frames()
	ed.chooser.hide()
	await frames()
	pan = v.pan
	move_held(at + Vector2(20, 0), 0)
	move_held(at + Vector2(50, 0), 0)
	eq("E3", "let go while a window was there: the room stays where it is", [v._drag, v.pan - pan], ["", Vector2.ZERO])
	button(at, true, MOUSE_BUTTON_MIDDLE)
	move_held(at + Vector2(10, 0), MOUSE_BUTTON_MASK_MIDDLE)
	button(at + Vector2(10, 0), false, MOUSE_BUTTON_MIDDLE)
	eq("E3", "the next time it moves it again", [v._drag, v.pan - pan], ["", Vector2(10, 0)])


## The number beside this word in the tab Doors
func door_field(word: String) -> SpinBox:
	var c := (ed._panels[2] as DoorPanel)._box.get_children()
	return c[c.find_custom(func(x: Node) -> bool: return x is Label and x.text == word) + 1]


## main.gd _exit_clm: of a door at the right edge only the place on its page counts, so it cannot come into the room.
## Whoever tries sees where it is, and is told.
func doors_at_the_edges() -> void:
	var p := ed.p
	var r := "_WestA_3"                        # 128 columns: its right door at 129 (Link arrives at 124), its left ones at -2
	ed.open_room(r)
	await tab(2)
	var steps := p._undo.size()
	var before := RoomBook.exits(p, r).duplicate(true)
	var door := func(n: String) -> Dictionary: return RoomBook.find_exit(p, r + n)[1]
	var to := func(n: String, d: Vector2) -> void:
		var box := RoomBook.exit_area(door.call(n), ed.view._size)
		ed.say("")
		await drag(px(box.get_center()), px(box.get_center() + d))
	ed.view.look_at_px(Vector2(1024, 300))
	await to.call("10", Vector2(-80, 0))
	eq("G4-01", "the right door dragged ten columns into the room: it stays beside it, and Link's place with it", [int(door.call("10").x), int(door.call("10").spawn_x), ed._status.text], [128, 123, RoomBook.AT_THE_EDGE])
	await press(KEY_Z, true)
	eq("G4-01", "... taken back in one step", [RoomBook.exits(p, r) == before, p._undo.size()], [true, steps])
	await to.call("10", Vector2(24, 0))
	eq("G4-01", "... to the other side it goes", [int(door.call("10").x), int(door.call("10").spawn_x), ed._status.text], [132, 127, ""])
	await press(KEY_Z, true)
	ed.view.sel_exit = r + "10"
	ed._panels[2].refresh()
	ed.say("")
	door_field("Left edge").value = 100
	await frames()
	eq("G4-01", "100 written as its left edge: the field shows where it is", [int(door.call("10").x), door_field("Left edge").value, ed._status.text], [128, 128.0, RoomBook.AT_THE_EDGE])
	ed.say("")
	door_field("Left edge").value = 90
	await frames()
	eq("G4-01", "... once more: nothing changes, so there is no step", [float(door_field("Left edge").get_line_edit().text), ed._status.text, p._undo.size()], [128.0, RoomBook.AT_THE_EDGE, steps + 1])
	p.undo()
	await frames()
	ed.say("")
	door_field("Link arrives, across").value = 40
	await frames()
	eq("G4-08", "Link cannot arrive left of the last page either", [int(door.call("10").spawn_x), door_field("Link arrives, across").value, ed._status.text], [96, 96.0, RoomBook.LAST_PAGE % 32])
	p.undo()
	await frames()
	ed.view.sel_exit = r + "20"
	ed._panels[2].refresh()
	const FAR := "The picture of this room does not go so far: Link arrives at its edge."
	# main.gd _set_pc_spawn_xy: from 24 px above the picture (it begins at -22) to 24 px above its lower edge (248)
	for k: Array in [[10, ""], [-5, ""], [-7, FAR], [28, ""], [30, FAR]]:
		ed.say("")
		door_field("Link arrives, down").value = k[0]
		await frames()
		eq("E3", "Link's place written into row %d" % k[0], [int(door.call("20").spawn_y), ed._status.text], [k[0], k[1]])
	while p._undo.size() > steps:
		p.undo()
	await frames()
	eq("G6-02", "a door has at least one row and one column", [door_field("Width").min_value, door_field("Height").min_value], [1.0, 1.0])
	ed.view.look_at_px(Vector2(0, 0))
	var at := RoomBook.arrival(door.call("20"), ed.view._size, 1).get_center()      # from row -3 on
	for k: Array in [[16, ""], [-80, FAR]]:
		ed.say("")
		await drag(px(at), px(at + Vector2(0, k[0])))
		eq("E3", "... dragged by %d rows" % (k[0] / 8), [int(door.call("20").spawn_y) * 8 + 16, ed._status.text], [int(at.y) + k[0], k[1]])
		await press(KEY_Z, true)
	var whole: Dictionary = door.call("20")
	eq("E3", "... and with its door", RoomBook.held_back(whole, 0, RoomBook.moved_exit(whole, Vector2i(0, -10), 128), ed.view.map(), 1), FAR)
	var middle := {"num": 0, "type": 16, "x": 10, "y": 20, "w": 4, "h": 4, "spawn_x": 11, "spawn_y": 20}
	eq("E3", "... to the side, where the picture stays in the middle", [2, 0].map(func(v: int) -> String:
		return RoomBook.held_back(middle, -8, RoomBook.moved_exit(middle, Vector2i(-8, 0), 128, false), ed.view.map(), v)), [FAR, ""])
	eq("E3", "... a lift brings him along, wherever that is", RoomBook.held_back(middle.merged({"num": 128, "type": 40}, true), 0, {"spawn_y": -30}, ed.view.map(), 1), "")
	ed.view.look_at_px(Vector2(0, 300))
	await to.call("21", Vector2(48, 0))
	eq("G4-01", "a left door dragged into the room: there it is, and does nothing", [int(door.call("21").x), ed._status.text, RoomBook.problems(p).map(func(w: Array) -> String: return w[1])], [4, RoomBook.TOO_FAR_IN, [RoomBook.LEFT_INSIDE % (r + "21")]])
	await press(KEY_Z, true)
	eq("G4-01", "... all of it taken back", [RoomBook.exits(p, r) == before, p._undo.size(), RoomBook.problems(p)], [true, steps, []])
	p._redo.clear()


## Said at once, not only in "Look for problems"
func new_doors_over_ground() -> void:
	ed.open_room("_WestA_3")
	await tab(2)
	var panel: DoorPanel = ed._panels[2]
	for k: Array in [[RoomBook.Way.LIFT_DOWN, "The lift stops at the ground: cut a hole into it over the whole way down (tab Tiles)."],
			[RoomBook.Way.FALL, "Link does not fall out here yet: cut a hole into the ground above the new door (tab Tiles)."], [RoomBook.Way.DOOR, ""]]:
		ed.say("")
		panel.add(k[0])
		await frames()
		eq("G4-04", "New door..., %s, over closed ground" % RoomBook.WAYS[k[0]], ed._status.text, k[1])
		ed.p.undo()
	var m: Dictionary = ed.view.map().duplicate(true)
	var walls: Array = m.layers[RoomBook.walls_layer(m)].data
	for i in 2 * int(m.width):                 # the two lowest rows are open, those above them are not
		walls[walls.size() - 1 - i] = 0
	ed.p.put(ed.view.path(), [], m)
	ed.say("")
	panel.add(RoomBook.Way.FALL)
	await frames()
	eq("E1", "New door..., Way out below, over a hole that is closed further up", ed._status.text, "Link does not get into the hole yet: cut it through all of the ground above the new door (tab Tiles).")
	ed.p.undo()
	ed.p.undo()
	ed.p._redo.clear()
	await frames()


## Clouds, stars, fires and falling water stand in a table of their own (main.gd _populate_spawns: niao.json).
func scenery() -> void:
	const NIAO := "res://data/niao.json"
	var p := ed.p
	var like := "_EastA_1"
	var steps := p._undo.size()
	var a := RoomBook.new_room(p, "WestA", like, true)
	eq("G5-07", "a copied room has the scenery of the other one", [p.at(NIAO, [like], []).is_empty(), p.at(NIAO, [a])], [false, p.at(NIAO, [like])])
	RoomBook.delete_room(p, a)
	eq("G5-07", "... and leaves none behind when it is deleted", [p.at(NIAO, [a]), p._undo.size() - steps], [null, 2])
	p.undo()
	eq("G5-07", "... one step back", p.at(NIAO, [a]), p.at(NIAO, [like]))
	p.undo()
	eq("G5-07", "... and one more: the copy is gone", [p.at(NIAO, [a]), RoomBook.exists(p, a), p._undo.size()], [null, false, steps])
	a = RoomBook.new_room(p, "WestA", like, false, Vector2i(64, 32))
	eq("G5-07", "a new room without the things of the other one has none", p.at(NIAO, [a]), null)
	p.undo()
	p._redo.clear()


func sizes() -> void:
	ed.open_room("_WestA_3")
	await tab(3)
	var p := ed.p
	var m := RoomBook.map(p, "_WestA_3").duplicate(true)
	var w := int(m.width)
	var h := int(m.height)
	var rows := RoomBook.rows(p, "_WestA_3").duplicate(true)
	var table := Palette.scene_table(m)
	(ed._panels[3] as RoomPanel)._resize(w + 32, h + 32)
	var n := RoomBook.map(p, "_WestA_3")
	var s := RoomBook.walls_layer(m)
	var walls := RoomBook.walls_of(m)
	var after := RoomBook.walls_of(n)
	var same := true
	for r in h:
		for c in w:
			same = same and after[(r + 32) * (w + 32) + c] == walls[r * w + c]
	eq("EDIT", "a larger room: what was there stays at the lower left", [int(n.width), int(n.height), n.layers[s].data.size(), same], [w + 32, h + 32, (w + 32) * (h + 32), true])
	eq("EDIT", "... its colours stay", Palette.scene_table(n), table)
	var right := RoomBook.exits(p, "_WestA_3").filter(func(e: Dictionary) -> bool: return int(e.num) == 16)
	eq("EDIT", "... the right edge moves along", right.map(func(e: Dictionary) -> int: return int(e.x)), right.map(func(_e: Dictionary) -> int: return w + 33))
	eq("EDIT", "... so do the entities", RoomBook.rows(p, "_WestA_3").map(func(r: Dictionary) -> Vector2: return EntityBook.place(r)),
		rows.map(func(r: Dictionary) -> Vector2: return EntityBook.place(r) + Vector2(0, 256)))
	await press(KEY_Z, true)
	eq("EDIT", "one step back", [RoomBook.map(p, "_WestA_3") == m, RoomBook.rows(p, "_WestA_3") == rows], [true, true])


## The mark beside the size, null = there is none
func follows() -> CheckBox:
	var c := (ed._panels[3] as RoomPanel)._box.get_children()
	var i := c.find_custom(func(x: Node) -> bool: return x is Label and "follows Link upwards" in x.text.replace("\n", " "))
	return c[i + 1] as CheckBox if i >= 0 else null


## A room of more than 32 rows whose view stays at the bottom (GmView, _View_Data & 1) never shows what is above.
func upper_page() -> void:
	const HIGH := "_DthMt_00"                  # 64 rows, view 1; its tiles are its own
	var p := ed.p
	var steps := p._undo.size()
	var view := func(r: String) -> int: return RoomBook.view_of(p, r)
	var size := func(w: int, h: int) -> void:
		await tab(3)
		(ed._panels[3] as RoomPanel)._resize(w, h)
		await frames()
	ed.open_room("_WestA_3")                   # 128 x 32, view 1
	await tab(3)
	eq("E6", "a room of 32 rows: nothing to choose", follows(), null)
	await size.call(96, 32)
	eq("E6", "... narrower: its view is as it was", [view.call("_WestA_3"), p.text_of(RoomBook.VIEW)], [1, ""])
	await size.call(96, 64)
	eq("E6", "... 64 rows: the picture goes up with him", [view.call("_WestA_3"), follows() != null and follows().button_pressed], [0, true])
	p.undo()
	await frames()
	eq("E6", "... one step back", [view.call("_WestA_3"), p.text_of(RoomBook.VIEW), follows(), p._undo.size()], [1, "", null, steps + 1])
	p.undo()
	ed.open_room("_PalcF_14")                  # 32 rows, view 3
	await size.call(64, 64)
	eq("E6", "... a view that also stays in the middle goes on doing that", view.call("_PalcF_14"), 2)
	p.undo()
	ed.open_room(HIGH)
	await tab(3)
	eq("E6", "an original of 64 rows is only looked at", [follows() != null and not follows().button_pressed, p._undo.size(), p.text_of(RoomBook.VIEW)], [true, steps, ""])
	var m := ed.view.map()
	await size.call(int(m.width), 96)
	eq("E6", "... made higher still: as it was", view.call(HIGH), 1)
	p.undo()
	await frames()
	for on: bool in [true, false]:
		if follows() != null:
			follows().button_pressed = on
		await frames()
		eq("E6", "... the mark set to %s" % on, [view.call(HIGH), follows() != null and follows().button_pressed == on, p._undo.size()], [0 if on else 1, true, steps + (1 if on else 2)])
	eq("E6", "... on and off again: nothing to write", p.text_of(RoomBook.VIEW), "")
	p.undo()
	await frames()
	eq("E6", "... undone: the mark shows it", follows() != null and follows().button_pressed, true)
	p.undo()
	var made := [["_WestA_3", false, Vector2i(64, 64), 0], ["_WestA_3", false, Vector2i(64, 32), 1], ["_PalcF_14", false, Vector2i(64, 96), 2],
		[HIGH, false, Vector2i(64, 64), 0], ["_WestA_3", true, Vector2i.ZERO, 1], [HIGH, true, Vector2i.ZERO, 1]]
	for k: Array in made:
		var r := RoomBook.new_room(p, "WestA", k[0], k[1], k[2])
		eq("E6", "a new room, %s of %s, %s" % ["a copy" if k[1] else "empty, with the tiles", k[0], k[2]], [view.call(r), p._undo.size()], [k[3], steps + 1])
		p.undo()
	RoomBook.own_map(p, HIGH)
	eq("E6", "its own tiles for a high room", view.call(HIGH), 1)
	p.undo()
	p._redo.clear()
	eq("E6", "all of it taken back", [p.text_of(RoomBook.VIEW), p._undo.size()], ["", steps])


func shared_map() -> void:
	var p := ed.p
	var t := ""
	for r: String in RoomBook.all(p):
		if RoomBook.users(p, RoomBook.tile(p, r)).size() > 1 and p.at(RoomBook.ROOMS, ["tiles", RoomBook.tile(p, r), "room"]) == r:
			t = RoomBook.tile(p, r)
			break
	var users := RoomBook.users(p, t)
	var owner: String = p.at(RoomBook.ROOMS, ["tiles", t, "room"])
	var other: String = users.filter(func(r: String) -> bool: return r != owner)[0]
	for r: String in [other, owner]:
		var lists := users.map(func(u: String) -> Array: return RoomBook.rows(p, u).duplicate(true))
		RoomBook.own_map(p, r)
		eq("EDIT", "%s gets a map of its own, the entities of all its rooms stay" % r,
			[RoomBook.tile(p, r) != t, RoomBook.map(p, r) == p.own(RoomBook.map_path(t)), users.map(func(u: String) -> bool: return RoomBook.rows(p, u) == lists[users.find(u)]).all(func(b: bool) -> bool: return b)],
			[true, true, true])
		p.undo()
	eq("EDIT", "taken back: nothing of it is left", [p.text_of(RoomBook.ROOMS), RoomBook.users(p, t) == users], ["", true])
	await frames()


# ------------------------------------------------------------------ a new adventure, played
func adventure() -> void:
	var p := ed.p
	ed.open_room("_WestA_3")
	ed._ask_room()
	ed._new.area.select(RoomBook.AREAS.keys().find("WestA"))
	ed._new.how.select(0)
	ed._new.dialog.confirmed.emit()
	ed._new.dialog.hide()
	await frames()
	var a := ed.view.room
	ed.make_room("WestA", "_WestA_3", false, Vector2i(64, 32))
	var b := ed.view.room
	var free := range(1, 256).map(func(n: int) -> String: return "_WestA_%X" % n).filter(func(r: String) -> bool: return not p.own(RoomBook.ROOMS).rooms.has(r))
	eq("EDIT", "two new rooms with free names", [a, b, RoomBook.tile(p, a), RoomBook.tile(p, b)], [free[0], free[1], "WestA_256", "WestA_257"])
	new_rooms = [a, b]
	eq("EDIT", "the program says which doors lead nowhere", RoomBook.problems(p).map(func(w: Array) -> String: return w[0]), [a, a, b, b])
	RoomBook.connect_exits(p, a + "10", b + "20")
	RoomBook.connect_exits(p, a + "20", b + "10")
	p.put(ModProject.MOD, ["start"], a + "20")
	eq("EDIT", "connected in a circle: nothing is wrong", RoomBook.problems(p), [])
	ed.open_room(b)
	await tab(1)
	var panel: EntityPanel = ed._panels[1]
	var ground := RoomBook.floor_at(RoomBook.map(p, b), 20) * 8
	panel._place(panel._objs.find("NPC_1"))
	await click(px(Vector2(160, ground)))
	panel._place(panel._objs.find("Bot_A"))
	await click(px(Vector2(320, ground)))
	await press(KEY_S, true)
	eq("EDIT", "saved", [p.unsaved(), RoomBook.rows(p, b).map(func(r: Dictionary) -> String: return r.obj)], [false, ["NPC_1", "Bot_A"]])
	ModFiles.set_roots([mod_dir])
	ModInfo.edit = false
	var m := boot_main()
	m.start_run_at(ModInfo.start())
	settle(m)
	eq("PLAY", "the new game starts in the first new room, on the ground", [m.current_room, m.player.yt + 32], [a, RoomBook.floor_at(RoomBook.map(p, a), 2) * 8])
	var way := []
	for i in 900:
		step(m, 1, GameInput.R)
		if way.is_empty() or way[-1] != m.current_room:
			way.append(m.current_room)
		if m.current_room == b and m.player != null and m._change_timer <= 0 and not m._room_spawn_due:
			break
	settle(m)
	step(m, 5)
	eq("PLAY", "to the right he walks into the second one", way, [a, b])
	var people := m.get_children().filter(func(n: Node) -> bool: return n is NPC)
	eq("PLAY", "there is the person, with their feet on the ground", [people.size(), people[0].yt + people[0].hh if not people.is_empty() and "hh" in people[0] else ground], [1, ground])
	eq("V23", "and the enemy", in_group("enemies").filter(func(e: Node) -> bool: return e.get("own_of") == "Bot_A:1").size(), 1)
	for e in in_group("enemies"):
		e.queue_free()
	way = [b]
	for i in 900:
		step(m, 1, GameInput.R)
		m.player.hp = 128 if "hp" in m.player else 0
		if way[-1] != m.current_room:
			way.append(m.current_room)
		if way.size() == 3:
			break
	eq("PLAY", "and out again on the other side, round the circle", way, [b, a, b])
	m.queue_free()
	await frames()


# ------------------------------------------------------------------ saving
func safety() -> void:
	var p := ed.p
	var before := files(place).size()
	eq("EDIT", "nothing outside the folder of the mod", files(place).filter(func(f: String) -> bool: return not f.begins_with("mods/")), [])
	eq("EDIT", "the game started from here plays this mod with saves of its own", Array(ed.trial(["--room=" + new_rooms[0]])).slice(-6), ["--mod", "testmod", "--trial", "--", "--home=" + place, "--room=" + new_rooms[0]])
	var out := []
	var rc := OS.execute(OS.get_executable_path(), PackedStringArray(["--headless"]) + ed.trial(["--room=" + new_rooms[1], "--play", "--spawncell=20,27", "--frames=60"]), out, true)
	eq("EDIT", "... and it does: it ends in that room", [rc, ("final_room=" + new_rooms[1]) in str(out[0])], [0, true])
	var t := Time.get_ticks_msec()
	ed._fill_rooms()
	note("room list filled in %d ms" % (Time.get_ticks_msec() - t))
	ed.open_room("_TownA_8")
	t = Time.get_ticks_msec()
	ed.view.rebuild()
	note("room drawn in %d ms" % (Time.get_ticks_msec() - t))
	RoomBook.delete_room(p, new_rooms[1])
	eq("EDIT", "a deleted room leaves nothing behind", [RoomBook.exists(p, new_rooms[1]), p.at(RoomBook.ROOMS, ["tiles", "WestA_257"]), p.at(RoomBook.MUSIC, ["rooms", new_rooms[1]]), p.has("res://data/rm_tile_data/WestA/WestA_257.json")], [false, null, null, false])
	eq("EDIT", "... but the doors that led there are named", RoomBook.problems(p).size(), 2)
	RoomBook.delete_room(p, "_WestA_3")
	eq("EDIT", "a room of the original cannot be deleted", RoomBook.exists(p, "_WestA_3"), true)
	p.save()
	eq("EDIT", "the map of the deleted room is only there as .bak", [FileAccess.file_exists(mod_dir + "/rm_tile_data/WestA/WestA_257.json"), FileAccess.file_exists(mod_dir + "/rm_tile_data/WestA/WestA_257.json.bak"), files(place).size() >= before], [false, true, true])
	var again := ModProject.new()
	again.open("testmod")
	eq("EDIT", "... with the same rooms marked", RoomBook.all(again).filter(func(r: String) -> bool: return RoomBook.is_mine(again, r)), ["_PalcA_3", new_rooms[0]])
	eq("EDIT", "opened again: everything as it was", [again.data(RoomBook.ROOMS) == p.data(RoomBook.ROOMS), bare(RoomBook.map(again, "_PalcA_3")) == bare(RoomBook.map(p, "_PalcA_3")) and not RoomBook.map(p, "_PalcA_3").is_empty(), again.at(ModProject.MOD, ["start"])],
		[true, true, new_rooms[0] + "20"])


# ------------------------------------------------------------------ for the tests of single parts
## An empty adventure, and the editor open with it
func fresh() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	mod_dir = place + "/mods/testmod"
	await open_editor()


func done() -> void:
	ed.queue_free()
	await frames()
	put_away(place)
	ModFiles.set_roots([])
