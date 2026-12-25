extends SceneTree
## Part of pack_smoke.ps1: how many files the pack has in some folders.
func n(d: String) -> int:
	var c := DirAccess.get_files_at(d).size()
	for x in DirAccess.get_directories_at(d):
		c += n(d.path_join(x))
	return c

func _init() -> void:
	for d in ["tests", "tools", "addons/godot_ai", "assets/sounds_all", "assets/sprites_all", "assets", "data", "scripts"]:
		print("INPACK %s %d" % [d, n("res://" + d) if DirAccess.dir_exists_absolute("res://" + d) else 0])
	quit()
