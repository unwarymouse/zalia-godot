extends SceneTree
## The licence texts of the engine and everything built into it, as the engine itself gives them, for the zip.
## Again after a change of the Godot version:
##     godot --headless --path godot -s <repo>/scripts/write_licenses.gd -- <repo>/docs/licenses/GODOT.txt


func _init() -> void:
	var line := "-".repeat(80)
	var out := PackedStringArray(["This game is made with the Godot Engine %s, https://godotengine.org" % Engine.get_version_info().string,
		"", Engine.get_license_text().strip_edges(), "", line, "Parts of the engine by others", line])
	for part in Engine.get_copyright_info():
		out.append("\n" + part.name)
		for p in part.parts:
			for c in p.copyright:
				out.append("  Copyright (c) " + c)
			out.append("  License: " + p.license)
	var texts := Engine.get_license_info()
	for l in texts:
		out.append_array(PackedStringArray(["", line, "License: " + l, line, texts[l].strip_edges()]))
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string("\n".join(out) + "\n")
	f.close()
	quit()
