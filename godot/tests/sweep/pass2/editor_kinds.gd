extends "res://tests/sweep/pass2/base.gd"
## Every kind and version of entity that the editor offers: put into a room of a mod as the editor does it, then the
## game must make it. (Pictures are made by tools/entity_pictures.gd; a kind without one is a box with its name.)

const ROOM := "_WestA_3"
## What makes nothing by itself in an empty room: [kind, why]
const QUIET := {}
## Lies on a bed below its place (spr_Zelda1_Sleep)
const AWAY := ["Zelda:1"]


func run() -> void:
	ModInfo.place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	var p := ModProject.new()
	eq("KIND", "a new mod", p.open("kinds"), "")
	EntityBook.load_all()
	eq("KIND", "every kind has a name of its own", EntityBook.kinds.values().map(func(k: Dictionary) -> String: return k.name).filter(func(n: String) -> bool: return n == "").size(), 0)
	var m := RoomBook.map(p, ROOM)
	var ground := RoomBook.floor_at(m, 20) * 8
	var inside := []
	var boxes := []
	for o: String in EntityBook.kinds:
		var row := EntityBook.new_row(o, Vector2(160, ground))
		var a := EntityBook.area(row)
		if absf(a.get_center().x - 160) > 4 or absf(a.end.y - ground) > 4:
			inside.append([o, a])
		if EntityBook.picture(row).is_empty():
			boxes.append(o)
	eq("KIND", "every kind is put down where the mouse is", inside, [])
	note("without a picture: %s" % ", ".join(boxes))
	eq("KIND", "at most ten kinds without a picture", boxes.size() <= 10, true)
	var far := []
	for key: String in EntityBook._pictures:
		var k: Dictionary = EntityBook.kinds.get(key.get_slice(":", 0), {})
		var pic: Array = EntityBook._pictures[key]
		if not Rect2(0, 0, k.get("w", 16), k.get("h", 16)).grow(8).intersects(Rect2(pic[4], pic[5], pic[2], pic[3])) and not key in AWAY:
			far.append(key)
	eq("V44", "every picture is where the entity stands, not where it goes later", far, [])
	# Elevator_init2.gml:4-6: x is the middle of its 24 pixels, y its upper edge
	eq("V44", "the lift too", EntityBook._pictures["ElevA:1"].slice(2).map(func(v: float) -> int: return int(v)), [24, 48, -12, 0])
	var main := boot_main()
	main.spawn_db.tiles[main.spawn_db.rooms[ROOM].tile].spawns = []
	enter(main, ROOM)
	settle(main)
	step(main, 20)
	var empty := parts(main)
	var none := []
	var n := 0
	for o: String in EntityBook.kinds:
		for ver: String in EntityBook.kinds[o].vers:
			var row := EntityBook.new_row(o, Vector2(160, ground))
			row.ver = int(ver)
			n += 1
			main.spawn_db.tiles[main.spawn_db.rooms[ROOM].tile].spawns = [ModProject.as_json(row)]
			Player.items = 0
			enter(main, ROOM)
			settle(main)
			step(main, 20)
			var now := parts(main)
			var made := now.keys().any(func(s: String) -> bool: return now[s] > empty.get(s, 0))
			var bad := errs.take()
			if not made or not bad.is_empty():
				none.append([o, ver, bad.slice(0, 1)])
	eq("KIND", "%d kinds and versions: the game makes each" % n, none.filter(func(e: Array) -> bool: return not QUIET.has(e[0])), [])
	main.queue_free()
	put_away(ModInfo.place)
	ModFiles.set_roots([])
	await process_frame


## Script of each node in the game -> how many there are
func parts(main: Node) -> Dictionary:
	var out := {}
	for c in main.find_children("*", "", true, false):
		var s: Script = c.get_script()
		if s != null and not c.is_queued_for_deletion():
			var key := s.resource_path if s.resource_path != "" else str(s.get_instance_id())
			out[key] = out.get(key, 0) + 1
	return out


func put_away(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		put_away(dir.path_join(d))
	DirAccess.remove_absolute(dir)
