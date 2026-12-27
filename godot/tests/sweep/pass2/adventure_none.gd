extends "base.gd"
## Without an adventure of one's own (no folder mods, an empty one, only the example in it) the way from the title into the file
## select is what it was before the page of adventures: the same frame, the same random numbers, no file.
## The numbers in WAS were taken from the game at 5ba1706, before there was such a page. This test names nothing that came with
## it, so it runs there as well.

const WAS := {
	"frames to the title": 7,
	"on the title": "aa955f39d6cbfa32ce1164137adbfe41",
	"the frame of Start": ["FILE_SELECT", true, true, "_FileSelect"],
	"at the file select": "fe6ff96e6e62cfa45eb3b17267b22311",
	"seeds": {"1_1": 1093139011, "1_2": 3201828284, "2_1": 3474274987, "2_2": 820692308, "3_1": 3059344649, "3_2": 1235622646},
	"the page": [1, 3],
	"after B and Backspace": ["FILE_SELECT", 1, 3, true, "_FileSelect"],
	"and still": "fe6ff96e6e62cfa45eb3b17267b22311",
}
var place: String


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	for case in [["no folder", []], ["an empty folder", ["mods"]], ["only the example", ["mods/example"]]]:
		put_away(place)
		DirAccess.make_dir_recursive_absolute(place)
		for d: String in case[1]:
			DirAccess.make_dir_recursive_absolute(place.path_join(d))
		if not case[1].is_empty() and case[1][0].ends_with("example"):
			write_text(place + "/mods/example/mod.json", '{"title": "Example"}')
		ModInfo.place = place
		await one(case[0])
	put_away(place)


func put_away(dir: String) -> void:
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(f))
		for d in DirAccess.get_directories_at(dir):
			put_away(dir.path_join(d))
		DirAccess.remove_absolute(dir)


func all_files(dir := "user://") -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir):
		if dir != "user://logs/":
			out.append(dir + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(all_files(dir + d + "/"))
	return out


## What the next random numbers come from: the engine's stream of the original, its other generator, and that of the port.
func luck() -> String:
	return str([GmEngineRng._i, GmEngineRng._st, GmRandom._b, GmRandom._started, SecretJokes.text_rows, Halloween._town_music]).md5_text()


func one(what: String) -> void:
	seed(1337)
	GmEngineRng.set_seed(4711)
	GmRandom.reset()
	Halloween._town_music.clear()
	OWSparkle._seed_pix.clear()                  # shuffled once in a program
	GameInput.force_pads = [0]
	var m: Node = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	m.set_physics_process(false)
	var got := {}
	var n := 0
	while m.mode != m.Mode.TITLE and n < 60:
		step(m)
		n += 1
	got["frames to the title"] = n
	step(m, 50)
	var before := all_files()
	got["on the title"] = luck()
	key(KEY_ENTER, true)
	step(m)
	got["the frame of Start"] = [m._MODE_NAMES[m.mode], m._title == null, m._fsel != null, m._music_theme]
	got["at the file select"] = luck()
	got["seeds"] = m._fsel.rando.seeds.duplicate()
	key(KEY_ENTER, false)
	for i in 200:
		if m._fsel.state == FileSelect.STATE_MAIN and not m._fsel.covered:
			break
		step(m)
	got["the page"] = [m._fsel.state, m._fsel.main_cursor]
	var pad := func(down: bool) -> void:
		var e := InputEventJoypadButton.new()
		e.button_index = JOY_BUTTON_B
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
	for way in [pad, func(down: bool) -> void: key(KEY_BACKSPACE, down)]:
		way.call(true)
		step(m, 3)
		way.call(false)
		step(m, 3)
	got["after B and Backspace"] = [m._MODE_NAMES[m.mode], m._fsel.state, m._fsel.main_cursor, m._fsel.counter1 > 0, m._music_theme]
	got["and still"] = luck()
	eq("NONE", "%s: nothing is written" % what, all_files(), before)
	for k: String in got:
		eq("NONE", "%s: %s" % [what, k], str(got[k]), str(WAS[k]))
	GameInput.force_pads = []
	m.queue_free()
	await process_frame
	await process_frame
