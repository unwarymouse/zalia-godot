extends "base.gd"
## Q18, Q19. A room with an authored empty spawn list has no spawns (main.gd:6724 room_spawns, extracted from
## rm_data_init_*.gml); the randomizer's two readers have to say the same. The worlds of a seed must stay what they are:
## they were matched with the original game's.
func world(db: Dictionary, sd: int) -> String:
	var g := RandoGen.new()
	g.apply_settings(RandoGen.debug_lane_settings())
	g.generate(1, sd, db)
	return JSON.stringify(g.sd_map).md5_text()


func run() -> void:
	var db: Dictionary = SceneLoader.load_json("res://data/spawns.json")
	var bare := []
	for r in db.rooms:
		if db.rooms[r].has("spawns") and db.rooms[r].spawns.is_empty() and db.tiles.get(str(db.rooms[r].get("tile", "")), {}).get("spawns", []).size():
			bare.append(r)
	note("rooms without spawns on a tile that has some: %s" % [bare])
	var rows := RandoGen.room_rows(db)
	eq("Q18", "room_rows gives them rows", bare.filter(func(r): return rows[r].size() > 0), [])
	m = boot_main()
	eq("Q18", "_rando_spawn_row gives them rows",
		bare.filter(func(r): return not m._rando_spawn_row(r + "_PRIO00").is_empty() or not m._rando_spawn_row(r + "_PRXM00").is_empty()), [])
	m.free()
	var clean := db.duplicate(true)
	for r in bare:
		clean.rooms[r].spawns = [{"obj": "none", "ver": 1, "trigger": "PRXM"}]      # an own row that is nothing: the tile's stay out
	for sd in [1, 777, 123456789]:
		eq("Q18", "seed %d builds the same world with and without those rows" % sd, world(db, sd), world(clean, sd))
	# Q19: a custom skin's sword pixel one step beside a base colour is no base colour (the shader swaps below 0.0037 =
	# less than 1/255), so from_file has nothing to do there.
	var b: Color = Player.base_colors()[0]
	var near := Color8(b.r8, b.g8 - 1 if b.g8 > 0 else 1, b.b8)
	var img := Image.create(PCSkins.COLS * PCSkins.CELL, 16 * PCSkins.CELL, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(0, 8 * PCSkins.CELL, 4, 4), near)
	var out := PCSkins.from_file(img)
	eq("Q19", "a sword pixel 1/255 beside a base colour stays", out.get_pixel(1, 4 * PCSkins.CELL + 1).to_html(), near.to_html())
