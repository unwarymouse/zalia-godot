extends "base.gd"
## OWN_ERRORS
## Q20. Developer lanes and custom files. No GML behind it: the port's own tools.
func run() -> void:
	m = boot_main()
	eq("Q20", "--rando-gen has its own save folder", m.soak_save_dir(PackedStringArray(["--rando-gen=5"])), "user://soak_slots/")
	eq("Q20", "a normal start has not", m.soak_save_dir(PackedStringArray([])), "")
	var fixed := []
	for f in ["res://scripts/main.gd"]:
		var i := 0
		for l in FileAccess.get_file_as_string(f).split("\n"):
			i += 1
			if "\"Q:/" in l and not l.strip_edges().begins_with("#"):
				fixed.append(i)
	eq("Q20", "folders of one machine in main.gd, lines", fixed, [])
	# a custom skin that cannot be read: Link is still to be seen
	write_text("user://broken.png", "no picture")
	var reg: Array = PCSkins._registry()
	reg.append({"name": "BROKEN", "creator": "?", "custom": true, "path": ProjectSettings.globalize_path("user://broken.png")})
	var idx := reg.size() - 1
	eq("Q20", "a damaged custom skin gives a sheet", PCSkins.texture(idx) != null, true)
	enter(m, "_WestA_00")
	PCSkins.current = idx
	errs.take()
	step(m, 60)
	eq("Q20", "with it: script errors", errs.take(), [])
	PCSkins.current = 0
	reg.pop_back()
	PCSkins._tex.erase(idx)
	DirAccess.remove_absolute("user://broken.png")
	m.free()
