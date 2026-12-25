extends SceneTree
## Compile gate (PORT_CONTRACT.md §10 step 2): load every project .gd and fail
## if any of them does not parse/compile. Godot exits 0 even when scripts are
## broken, so this gate turns compile failures into an explicit exit code.
## Run: godot --headless --path godot -s tools/check_scripts_compile.gd
## Pass = a `COMPILE_GATE scripts=<n> failed=0` line AND exit 0. If that line
## is missing, the gate itself did not compile/run — treat as a failure.
##
## Detection, verified empirically on Godot 4.7.stable (W1-A self-test):
##   * a parse error AND an analyzer error (undefined identifier) both leave
##     ResourceLoader.load() returning a NON-null GDScript (the engine prints
##     "SCRIPT ERROR: Parse Error: ..." + "Failed to load script ... Parse
##     error") whose can_instantiate() is false — that is the signal that fires;
##   * `load() == null` and "not a GDScript" are still checked in case a future
##     engine build returns null instead.
## Excludes res://addons/ (third-party) and res://.godot/ (import cache).

const SKIP_DIRS: Array[String] = ["res://addons", "res://.godot"]

var _done := false


func _initialize() -> void:
	# Services first (ServiceBoot), so a script whose static init reaches Svc
	# finds them. A broken service would make ServiceBoot's `.new()` return
	# null and abort _initialize, so pre-check them and skip the install
	# instead (the broken service is still reported by the main loop below).
	var services_ok := true
	for entry: Array in ServiceBoot.SERVICES:
		if _check(str(entry[1])) != "":
			services_ok = false
	if services_ok:
		ServiceBoot.install(get_root())
	else:
		print("COMPILE_GATE note: a service script is broken; ServiceBoot.install skipped")

	var paths: Array[String] = []
	var failed: Array[String] = []
	_collect("res://", paths, failed)
	paths.sort()

	for p in paths:
		var why := _check(p)
		if why != "":
			failed.append(p)
			print("COMPILE_FAIL %s (%s)" % [p, why])

	print("COMPILE_GATE scripts=%d failed=%d" % [paths.size(), failed.size()])
	_done = true
	quit(1 if failed.size() > 0 else 0)


## Watchdog: a runtime error aborts _initialize before quit(); without this
## the headless tree would idle forever. First frame after an aborted run
## exits non-zero instead of hanging.
func _process(_delta: float) -> bool:
	if not _done:
		_done = true
		print("COMPILE_GATE aborted (runtime error inside the gate)")
		quit(1)
	return false


## Returns "" when the script compiled, else a short reason.
func _check(path: String) -> String:
	if not ResourceLoader.exists(path):
		return "ResourceLoader.exists false"
	var res: Resource = ResourceLoader.load(path)
	if res == null:
		return "load returned null"
	var scr := res as GDScript
	if scr == null:
		return "not a GDScript (%s)" % res.get_class()
	if not scr.can_instantiate():
		return "can_instantiate false"
	return ""


## An unreadable directory is itself a gate failure (cannot pass silently).
func _collect(dir_path: String, out: Array[String], failed: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		failed.append(dir_path)
		print("COMPILE_FAIL %s (DirAccess.open error %d)" % [dir_path, DirAccess.get_open_error()])
		return
	for sub in dir.get_directories():
		var child := dir_path.path_join(sub)
		if child in SKIP_DIRS:
			continue
		_collect(child, out, failed)
	for f in dir.get_files():
		if f.get_extension() == "gd":
			out.append(dir_path.path_join(f))
