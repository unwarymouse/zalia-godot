extends SceneTree
## Headless probe: build TileDB, load EVERY scene JSON + overworld off-tree,
## report totals + unresolved tilesets. Exit 0 on success, 1 on failure.
## Run: godot --headless --path . -s tests/probe_load_all.gd

func _init() -> void:
	var t0 := Time.get_ticks_msec()
	TileDB.build()
	print("TileDB: %d scene sources, %d ow sources" % [
		TileDB.scene_set.get_source_count(), TileDB.ow_set.get_source_count()])

	var names := SceneLoader.list_scenes()
	print("scene JSONs found: ", names.size())
	if names.is_empty():
		printerr("FAIL: no scene data")
		quit(1)
		return

	var totals := {"cells": 0, "skipped_cells": 0, "solids": 0, "flips": 0}
	var failed: Array[String] = []
	var empty_draw: Array[String] = []
	for n in names:
		var node := SceneLoader.build_scene(n)
		if node == null:
			failed.append(n)
			continue
		var st: Dictionary = node.get_meta("stats")
		for k in totals:
			totals[k] += int(st.get(k, 0))
		if int(st.get("layers_drawn", 0)) == 0:
			empty_draw.append(n)
		node.free()

	var ow := SceneLoader.build_overworld()
	if ow == null:
		failed.append("OvrwA_00")
	else:
		print("overworld: ", ow.get_meta("stats"))
		ow.free()

	print("totals: ", totals)
	print("scenes with zero drawn layers: ", empty_draw.size(), " ", empty_draw.slice(0, 10))
	print("unresolved tilesets: ", TileDB.missing)
	print("failed loads: ", failed.size(), " ", failed.slice(0, 10))
	print("elapsed_ms: ", Time.get_ticks_msec() - t0)
	if failed.size() > 0:
		printerr("FAIL")
		quit(1)
	else:
		print("PROBE_OK")
		quit(0)
