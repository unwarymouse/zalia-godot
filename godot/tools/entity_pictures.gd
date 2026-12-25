extends SceneTree
## The pictures of the editor's list of entities: each kind of data/entity_kinds.json as the running game shows it.
## Needs a display (not --headless):
##   Godot --path godot -s tools/entity_pictures.gd -- [--only=Bot_A,NPC_1]
## Writes assets/editor/entities.png and data/entity_pictures.json: "<object>:<version>[:<looks like>:<colour>]" ->
## [x, y, w, h in the picture, dx, dy from the place in the table (its upper left corner)].

const SB := preload("res://tests/service_boot.gd")
const SIZE := 320
const AT := Vector2(160, 160)
## Kinds that are somewhere else by the time their picture is taken -> where it is when they stand at their row
const FIRST := {"ElevA": Vector2i(-12, 0), "Boon01": Vector2i.ZERO, "GeruB": Vector2i.ZERO, "Moa_B": Vector2i(0, 1), "Thunderbird01": Vector2i(-8, 1)}
# what shows nothing of itself when Link comes in: a picture from the game's files and its colours
const STILL := {"BoBoA": ["spr_BossBot1", "BLU"], "LeevA": ["spr_Leever1", "BLU"], "Carock01": ["spr_Carock_1a", "RED"],
	"Barba01": ["spr_Barba_1a", "ORG"], "Bago01": ["spr_Bago1", "RED"], "SmasherTrap01": ["spr_Block06", "BGR"],
	"CrHoA": ["spr_Stone_Crystal_Slot_1a", "BGR"], "Spawner_FallingBlock": ["spr_Block_01a", "BGR"]}
# ... and what brings others in or hides: their picture
const LIKE := {"SpBaA": "Bago01:1", "SpGrA": "MoblB:1", "SpMaA": "Mau_A:1", "SpMoA": "MobyA:1", "SpPoA": "BubbA:1",
	"SpWoA": "WosuA:1", "Spawner_Boggnipp": "Boggnipp01:1", "Kakusu001": "Kakusu002:1",
	"Kakusu006": "Kakusu002:1", "Kakusu009": "Kakusu002:1", "Kakusu010": "Kakusu002:1", "Kakusu011": "Kakusu002:1",
	"Challenge_Secret01": "ItmF0:1", "Challenge_IntermittentPlatformSequence": "PlatformA:1"}
const PEOPLE := ["ORG", "RED", "BLU", "PUR"]
var m: Node
var box: SubViewport
var rows := {}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	RenderingServer.render_loop_enabled = false
	SaveGame.dir = "user://entity_pictures/"
	DirAccess.make_dir_recursive_absolute(SaveGame.dir)
	seed(1)
	SB.install(get_root())
	m = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	m.set_physics_process(false)
	if m._title != null:
		m._title.queue_free()
		m._title = null
	box = SubViewport.new()
	box.size = Vector2i(SIZE, SIZE)
	box.transparent_bg = true
	box.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(box)
	var kinds: Dictionary = JSON.parse_string(ModFiles.text("res://data/entity_kinds.json")).kinds
	_find_rows()
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	var got := {}
	for o: String in kinds:
		if not only.is_empty() and not only.has(o):
			continue
		for v: String in kinds[o].vers:
			var p := await _picture(o, int(v), "", "", kinds[o])
			if p.is_empty() and STILL.has(o):
				p = await _still(STILL[o], Vector2i(int(kinds[o].w), int(kinds[o].h)))
			if p.is_empty() and not LIKE.has(o):
				print("NONE %s:%s" % [o, v])
			elif not p.is_empty():
				p[1] = FIRST.get(o, p[1])
				got["%s:%s" % [o, v]] = p
	if only.is_empty() or only.has("NPC_1"):       # everybody in every colour, for all kinds of people
		var looks := {}
		for o: String in kinds:
			for look: String in kinds[o].get("sets", {}).get("sprite", []):
				looks[look] = true
		for look: String in looks:
			for pal: String in PEOPLE:
				got["NPC_1:1:%s:%s" % [look, pal]] = await _picture("NPC_1", 1, look, pal, kinds["NPC_1"])
	_write(got)
	quit()


## One of the game's files, standing in the middle of the ground of its box
func _still(what: Array, size: Vector2i) -> Array:
	var s := Sprite2D.new()
	s.texture = load("res://assets/enemies/%s_0.png" % what[0])
	s.material = m.current.get_meta("bgr1_material") if what[1] == "BGR" else Palette.mob_material(what[1])
	s.centered = false
	s.position = AT + Vector2(size.x / 2 - s.texture.get_width() / 2, size.y - s.texture.get_height())
	box.add_child(s)
	RenderingServer.force_draw(false)
	await process_frame
	RenderingServer.force_draw(false)
	var img := box.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	s.queue_free()
	var r := img.get_used_rect()
	return [img.get_region(r), r.position - Vector2i(AT)]


## object:version -> [room, row]
func _find_rows() -> void:
	var db: Dictionary = m.spawn_db
	for room: String in db.rooms:
		var r: Dictionary = db.rooms[room]
		var list: Array = r.spawns if r.has("spawns") else (db.tiles.get(r.tile, {}).get("spawns", [])
			if db.tiles.get(r.tile, {}).get("room") == room else [])
		for s: Dictionary in list:
			for key: String in ["%s:%d" % [s.obj, int(s.ver)], str(s.obj)]:
				if not rows.has(key):
					rows[key] = [room, s]


func _picture(o: String, ver: int, look: String, pal: String, kind: Dictionary) -> Array:
	var at: Array = rows.get("%s:%d" % [o, ver], rows.get(o, ["_WestA_1", {"obj": o, "id": kind.id, "ver": ver, "x": 400, "y": 100}]))
	var room: String = at[0]
	var s: Dictionary = at[1].duplicate(true)
	s.ver = ver
	s.erase("quest")
	s.erase("strong")
	if look != "":
		s.sprite = look
		s.pal = pal
	if not o.begins_with("NPC_") and s.get("trigger") == "PRXM":
		s.trigger = "PRIO"
	var info: Dictionary = m.spawn_db.rooms[room]
	var had = info.get("spawns")
	var dark = info.get("dark")
	info.spawns = [s]
	info.erase("dark")
	Player.items = PlatformRaft.ITM_RAFT
	SaveGame.consumed = {}
	m._area_dead.clear()
	m._enter_room(room, "")
	_step(s, 4)
	var out := []
	for i in 6:
		out = await _take(s)
		if not out.is_empty():
			break
		_step(s, 40)
	if had == null:
		info.erase("spawns")
	else:
		info.spawns = had
	if dark != null:
		info.dark = dark
	return out


## Link stands beside it: what is out of view does not draw itself
func _step(s: Dictionary, n: int) -> void:
	for i in n:
		m.player.xl = int(s.x) - 72 if int(s.x) >= 96 else int(s.x) + 72
		m.player.yt = maxi(16, int(s.y) - 8)
		GmView.snap(m.player.xl + 8, m.player.yt + 16)
		m._physics_process(1.0 / 60.0)


## Everything the row made, taken out of the room for one picture
func _take(s: Dictionary) -> Array:
	var holder := Node2D.new()
	holder.position = AT - Vector2(int(s.x), int(s.y))
	box.add_child(holder)
	var back := []
	for n in get_nodes_in_group("spawned"):
		if n is Node2D and not n.is_queued_for_deletion() and n.get_script() != m.SpawnMarker and not n.is_in_group("scenery") \
				and (n.has_meta("dbg_spawn") or n is Pushable or n is ChallengePushMatch) and n.get_parent() == m:
			back.append(n)
	for n: Node2D in back:
		m.remove_child(n)
		holder.add_child(n)
	RenderingServer.force_draw(false)
	await process_frame
	RenderingServer.force_draw(false)
	var img := box.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	for n: Node2D in back:
		if is_instance_valid(n):
			holder.remove_child(n)
			m.add_child(n)
	holder.queue_free()
	var r := img.get_used_rect()
	if r.size.x < 3 or r.size.y < 3:
		if "--why" in OS.get_cmdline_user_args():
			print("WHY ", s.obj, ":", s.ver, " ", m.current_room, " link ", Vector2(m.player.xl, m.player.yt), " at ", Vector2(int(s.x), int(s.y)), " ", back.map(func(n: Node) -> Array:
				return [n.get_script().get_global_name(), n.visible, n.modulate.a, Vector2(n.position) - Vector2(int(s.x), int(s.y)), n.get("dstate")] if is_instance_valid(n) else ["gone"]))
		return []
	return [img.get_region(r), r.position - Vector2i(AT)]


## All pictures side by side, the tall ones first
func _write(got: Dictionary) -> void:
	var keys := got.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return got[a][0].get_height() > got[b][0].get_height())
	var sheet := Image.create(1024, 1024, false, Image.FORMAT_RGBA8)
	var pen := Vector2i.ZERO
	var line := 0
	var table := {}
	for k: String in keys:
		var img: Image = got[k][0]
		var size := img.get_size()
		if pen.x + size.x > sheet.get_width():
			pen = Vector2i(0, pen.y + line + 1)
			line = 0
		line = maxi(line, size.y)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, size), pen)
		table[k] = [pen.x, pen.y, size.x, size.y, got[k][1].x, got[k][1].y]
		pen.x += size.x + 1
	var rest := Image.create(1024, pen.y + line, false, Image.FORMAT_RGBA8)
	rest.blit_rect(sheet, Rect2i(0, 0, 1024, pen.y + line), Vector2i.ZERO)
	DirAccess.make_dir_recursive_absolute("res://assets/editor")
	rest.save_png("res://assets/editor/entities.png")
	for o: String in LIKE:
		if table.has(LIKE[o]):
			table[o + ":1"] = table[LIKE[o]]
	if table.has("NPC_1:1:Bill:RED"):
		table["SpNPA:1"] = table["NPC_1:1:Bill:RED"]
	keys = table.keys()
	keys.sort()
	var f := FileAccess.open("res://data/entity_pictures.json", FileAccess.WRITE)
	f.store_string("{\n" + ",\n".join(keys.map(func(k: String) -> String: return " %s: %s" % [JSON.stringify(k), JSON.stringify(table[k])])) + "\n}\n")
	f.close()
	print("PICTURES ", keys.size(), " height ", rest.get_height())
