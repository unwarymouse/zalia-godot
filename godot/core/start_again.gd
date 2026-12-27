class_name StartAgain
## Ends the program and starts it once more, with the arguments of this start but for --mod. What it should play then stands
## in a file (ModInfo.choose).

static var not_on := ["web", "ios"]             # on Android it works, whatever the manual says

static var start: Callable = _start            # what really starts a program: the tests put something else here


static func possible() -> bool:
	return not not_on.any(OS.has_feature)


static func go(tree: SceneTree) -> void:
	start.call(tree, arguments(OS.get_cmdline_args(), OS.get_cmdline_user_args()))


## Those of the engine (--audio-driver ...) are not among them, it keeps them to itself.
static func arguments(own: PackedStringArray, user: PackedStringArray) -> PackedStringArray:
	own = _without_mod(own)
	user = _without_mod(user)
	return own + (PackedStringArray(["--"]) + user if not user.is_empty() else PackedStringArray())


## `--mod NAME` and `--mod=NAME`, as ModInfo.wanted reads them
static func _without_mod(args: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = []
	var its_name := false
	for a in args:
		if a == "--mod" or a.begins_with("--mod="):
			its_name = a == "--mod"
		elif its_name and not a.begins_with("-"):
			its_name = false
		else:
			its_name = false
			out.append(a)
	return out


static func _start(tree: SceneTree, args: PackedStringArray) -> void:
	if DisplayServer.get_name() == "headless":
		print("START AGAIN ", args)            # --headless does not come along: there would be a window
	elif OS.has_feature("editor"):             # a run of the project, where the engine does not do it
		OS.create_process(OS.get_executable_path(), PackedStringArray(["--path", ProjectSettings.globalize_path("res://")]) + args)
	else:
		OS.set_restart_on_exit(true, args)
	tree.quit()
