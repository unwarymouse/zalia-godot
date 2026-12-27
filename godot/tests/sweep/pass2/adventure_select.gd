extends "base.gd"
## The page of the file select on which one chooses an adventure (ui/adventure_select.gd), and how the choice gets to the next start
## of the program (core/mod_info.gd, core/start_again.gd). That nothing changes without an adventure: adventure_none.gd.

var place: String
var starts: Array = []                         # the arguments of every start that was asked for
var dir: String


func run() -> void:
	dir = SaveGame.dir
	place = ProjectSettings.globalize_path(dir) + "place"
	Unpacker.trash = func(what: String) -> Error:
		put_away(what)
		return OK
	AdventureSelect.picker = func(then: Callable) -> Error:
		answer_file = then
		return OK
	StartAgain.start = func(_tree: SceneTree, args: PackedStringArray) -> void: starts.append(Array(args))
	fresh([])
	words_of_strangers()
	the_choice()
	the_last_one()
	newer_one_that_crashes()
	too_deep_since()
	closed_early()
	test_programs()
	options()
	saves()
	arguments()
	when_it_appears()
	the_list()
	strange_words()
	steering()
	many()
	gone()
	not_an_adventure()
	what_can_be_played()
	starting()
	await adding()
	await adding_again()
	await adding_and_the_old_one()
	await adding_faults()
	words_on_the_page()
	await from_the_title()
	await from_register()
	await after_the_restart()
	whole_program()
	fresh([])
	Unpacker.trash = Callable()                # they would outlive this script, and the program would fall over them at its end
	AdventureSelect.picker = Callable()
	StartAgain.start = Callable()


# ------------------------------------------------------------------ helpers
func put_away(at: String) -> void:
	if DirAccess.dir_exists_absolute(at):
		for f in DirAccess.get_files_at(at):
			DirAccess.remove_absolute(at.path_join(f))
		for d in DirAccess.get_directories_at(at):
			put_away(at.path_join(d))
		DirAccess.remove_absolute(at)


func mod(n: String, info: Variant) -> void:
	DirAccess.make_dir_recursive_absolute(place + "/mods/" + n)
	if info != null:
		write_text(place + "/mods/%s/mod.json" % n, info if info is String else JSON.stringify(info))


## The program as it starts, with these adventures: [name, mod.json or null] each
func fresh(mods: Array) -> void:
	put_away(place)
	DirAccess.make_dir_recursive_absolute(place)
	ModInfo.place = place
	for e in mods:
		mod(e[0], e[1])
	for f in [ModInfo.NEXT, ModInfo.LAST]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	start([])


## What the program does first
func start(args: Array) -> void:
	SaveGame.dir = dir
	ModFiles.boot(PackedStringArray(args))


func now() -> Array:
	return [Array(ModInfo.names), ModInfo.chosen, ModInfo.fault, SaveGame.dir, Array(ModFiles.roots)]


## What `now` says when the original runs
func original(by_choice := false) -> Array:
	return [[], by_choice, "", dir, []]


func quest(by_choice := true) -> Array:
	return [["Quest"], by_choice, "", "user://mods/Quest/", [place + "/mods/Quest"]]


const NONE := {}
const START := {"pause_pressed": true}
const JUMP := {"jump_pressed": true}
const SELECT := {"magic_pressed": true}
const PAD_B := {"other1_pressed": true}
const DOWN := {"held": GameInput.D}
const UP := {"held": GameInput.U}
var page: AdventureSelect
var asked: Array = []                          # for which folders the page has asked if there is a recycle bin
var answer_file: Callable                      # what the window for the file calls in the end


## The page as the title opens it, with its picture up
func open_page() -> void:
	if page != null:
		page.free()
	page = AdventureSelect.new()
	get_root().add_child(page)
	page.open()
	push(NONE, 20)


## `n` frames of the page, on the first of them with this button
func push(what: Dictionary, n := 2) -> void:
	for i in n:
		GameInput.pause_pressed = i == 0 and what == START
		GameInput.jump_pressed = i == 0 and what == JUMP
		GameInput.magic_pressed = i == 0 and what == SELECT
		GameInput.other1_pressed = i == 0 and what == PAD_B
		GameInput.held_prev = 0
		GameInput.held = what.get("held", 0) if i == 0 else 0
		page.tick()
	GameInput.held = 0


## The words on the page, those of the small font behind the title they belong to
func texts() -> Array:
	return page.layout().filter(func(e: Dictionary) -> bool: return e.t == "text").map(func(e: Dictionary) -> String: return e.s)


func titles() -> Array:
	return page.entries.map(func(e: Dictionary) -> String: return e.title)


## What stands outside of the page's frame, or of the space below it
func outside() -> Array:
	var f := Rect2i(AdventureSelect.X + 8, AdventureSelect.Y, AdventureSelect.CLMS * 8 - 16, AdventureSelect.ROWS * 8 - 8)
	var below := Rect2i(AdventureSelect.X, f.end.y + 8, AdventureSelect.CLMS * 8, 270 - f.end.y - 8 - 4)
	return page.layout().filter(func(e: Dictionary) -> bool:
		var r := Rect2i(e.x, e.y, 1, 1)
		if e.t == "text":
			r.size = Vector2i(e.s.length(), 1) * int(RandoUI.FONT_W[e.font])
		return not f.encloses(r) and not below.encloses(r) and e.t != "rect")


# ------------------------------------------------------------------ step by step
func words_of_strangers() -> void:
	var about := func(t: Variant) -> Array:
		fresh([["a", t]])
		var d := ModInfo.about(place + "/mods/a")
		return [d.title, d.author]
	eq("WORDS", "title and author", about.call({"title": " My Quest ", "author": "Jürgen"}), ["My Quest", "Jürgen"])
	eq("WORDS", "no mod.json", about.call(null), ["", ""])
	eq("WORDS", "a damaged one", about.call('{"title": "x"'), ["", ""])
	eq("WORDS", "one that is a list", about.call('["title"]'), ["", ""])
	eq("WORDS", "an empty one", about.call(""), ["", ""])
	eq("WORDS", "other kinds than words", about.call({"title": 5, "author": {"a": 1}}), ["", ""])
	eq("WORDS", "null and nothing but blanks", about.call({"title": null, "author": " \n\t "}), ["", ""])
	eq("WORDS", "line breaks and other signs that are no letters", about.call({"title": "A\nB\r\nC\tD", "author": "a\u007fb"}), ["A B  C D", "a b"])
	eq("WORDS", "10,000 letters: as many as one can still read", about.call({"title": "x".repeat(10000)})[0], "x".repeat(ModInfo.LINE))


func the_choice() -> void:
	fresh([["Quest", {"title": "My Quest"}], ["example", {}]])
	eq("NEXT", "nothing was chosen: the original", now(), original())
	eq("NEXT", "an adventure is chosen: written down for the next start", [ModInfo.choose("Quest"), read_text(ModInfo.NEXT)], [true, "Quest"])
	start([])
	eq("NEXT", "the next start takes it, as --mod does, and remembers why", now(), quest())
	eq("NEXT", "... and the file is gone", FileAccess.file_exists(ModInfo.NEXT), false)
	eq("NEXT", "... its mod.json counts", ModInfo.text("title"), "My Quest")
	start([])
	eq("NEXT", "it did not get as far as its title: the start after that is the original again", now(), original())
	ModInfo.choose("")
	eq("NEXT", "the original is a choice too, with a word of its own that no folder can have", [read_text(ModInfo.NEXT), ModInfo.good_name(ModInfo.ORIGINAL)], [ModInfo.ORIGINAL, false])
	start([])
	eq("NEXT", "... it starts, and remembers why", [now(), FileAccess.file_exists(ModInfo.NEXT)], [original(true), false])
	write_text(ModInfo.NEXT, "")
	start([])
	eq("NEXT", "an empty file, as a full disk leaves it, is no choice: the original with its title", [now(), FileAccess.file_exists(ModInfo.NEXT)], [original(), false])
	ModInfo.choose("quest")
	start([])
	eq("NEXT", "capital letters: the folder's own count, the saves depend on it", now(), quest())
	for n in ["gone", "..", "../mods/Quest", "-x", ".unpacking", "Quest/", "a\nb", "x".repeat(5000)]:
		mod("-x", null)
		mod(".unpacking", null)
		ModInfo.choose(n)
		start([])
		eq("NEXT", "'%s' is none: the original, without a message" % n.left(14).c_escape(), [now(), FileAccess.file_exists(ModInfo.NEXT)], [original(), false])
	ModInfo.choose("Quest")
	ModInfo.forget_choice()
	start([])
	eq("NEXT", "a choice can be taken back", now(), original())


## So many frames of the title or the file select
func runs(frames := ModInfo.SURE) -> void:
	for i in frames:
		ModInfo.it_runs()


## The user, 2026-12-26: the game starts with the adventure that was played last.
func the_last_one() -> void:
	fresh([["Quest", {"title": "My Quest"}], ["Other", {}]])
	runs()
	eq("LAST", "the original writes nothing down", FileAccess.file_exists(ModInfo.LAST), false)
	ModInfo.choose("quest")
	start([])
	runs(ModInfo.SURE - 1)
	eq("LAST", "an adventure was chosen and starts: not written down before it runs, it could end the program each time", FileAccess.file_exists(ModInfo.LAST), false)
	runs(1)
	for i in 3:
		start([])
		eq("LAST", "start %d after that: the same adventure, and its title comes first" % (i + 1), now(), quest(false))
		eq("LAST", "... until it runs nothing is written down", FileAccess.file_exists(ModInfo.LAST), false)
		runs()
	for args in [["--mod", "Other"], ["--mods=" + place], ["--edit"], ["--edit", "Other"], ["--mod", "Other", "--trial"], ["--trial"], ["--room=_WestA_3", "--play"]]:
		start(args)
		var with_it: bool = ModInfo.names.has("Quest")
		runs()
		eq("LAST", "started with %s: not used, not changed" % " ".join(args).replace(place, "FOLDER"), [with_it, read_text(ModInfo.LAST).to_lower()], [false, "quest"])
	start([])
	eq("LAST", "... and the start after them plays it", now(), quest(false))
	start([])
	eq("LAST", "it ended before its title was there: the original the next time", now(), original())
	runs()
	start([])
	eq("LAST", "... and from then on", now(), original())
	for other in ["Other", ""]:
		ModInfo.choose("Quest")
		start([])
		runs()
		ModInfo.choose(other)
		start([])
		eq("LAST", "then %s is chosen" % (other if other != "" else "the original"), [Array(ModInfo.names), ModInfo.chosen], [[other] if other != "" else [], true])
		runs()
		start([])
		eq("LAST", "... it is what the next start plays", [Array(ModInfo.names), ModInfo.chosen, FileAccess.file_exists(ModInfo.LAST)], [[other] if other != "" else [], false, false])
	ModInfo.choose("Quest")
	start([])
	runs()
	put_away(place + "/mods/Quest")
	start([])
	eq("LAST", "its folder is gone: the original, without a message", now(), original())
	for words in ["", ModInfo.ORIGINAL, "..", "../mods/Other", "a\nb", "x".repeat(5000)]:
		write_text(ModInfo.LAST, words)
		start([])
		eq("LAST", "'%s' stands there: the original, as if nothing did" % words.left(14).c_escape(), [now(), FileAccess.file_exists(ModInfo.LAST)], [original(), false])


## The adventure that ran is chosen again, as a newer zip of it was added, or another one is, and that ends the program.
func newer_one_that_crashes() -> void:
	for n in ["Quest", "Other"]:
		fresh([["Quest", {}], ["Other", {}]])
		ModInfo.choose("Quest")
		start([])
		runs()
		ModInfo.choose(n)
		start([])
		eq("G2-04", "Quest ran, now %s is chosen" % n, [Array(ModInfo.names), ModInfo.chosen, FileAccess.file_exists(ModInfo.LAST)], [[n], true, false])
		start([])
		eq("G2-04", "... it ended before its title was there: the next start is the original at once", now(), original())


## Somebody plays Quest, and unpacks a newer zip of it by hand, one folder too deep: the original would run on the saves of Quest.
func too_deep_since() -> void:
	var saves_there := func() -> Dictionary:
		var out := {}
		for f in DirAccess.get_files_at("user://mods/Quest/"):
			out[f] = FileAccess.get_file_as_bytes("user://mods/Quest/" + f)
		return out
	var move := func() -> void:
		put_away(place + "/mods/Quest")
		mod("Quest/Quest", {"title": "My Quest 2"})
	var deep := "THE ADVENTURE LIES ONE FOLDER TOO DEEP. PUT WHAT IS IN MODS/QUEST/QUEST INTO MODS/QUEST."
	fresh([["Quest", {"title": "My Quest"}], ["Empty", null]])
	ModInfo.choose("Quest")
	start([])
	runs()
	empty_folder()
	SaveGame.register_slot(1, "QUEST   ", 1, {}, {1: 1, 2: 2})
	var before: Dictionary = saves_there.call()
	eq("G2-01", "(Quest has a saved game and is the last one)", [now(), before.is_empty(), read_text(ModInfo.LAST)], [quest(), false, "Quest"])
	move.call()
	open_page()
	page.stand_on("Quest")
	push(START, 1)
	eq("G2-01", "its new folder has the adventure one deeper, while the old one still runs: Start on it says so", [page.said, page.leave], [deep, false])
	start([])
	eq("G2-01", "... the next start: the original with its own saves, as if Quest was gone", [now(), AdventureSelect.running_title()], [original(), "ZALIA"])
	runs()
	ModInfo.it_ends(100)
	start([])
	eq("G2-01", "... and the one after that", [now(), FileAccess.file_exists(ModInfo.LAST)], [original(), false])
	eq("G2-01", "... the page says why", start_on("Quest"), [0, "", deep, []])
	eq("G2-01", "... and calls only the original the one that runs", page.layout().filter(func(e: Dictionary) -> bool: return e.t == "text" and e.s == AdventureSelect.RUNNING).map(func(e: Dictionary) -> int: return e.y), [AdventureSelect.LIST_Y + 10])
	ModInfo.choose("Quest")
	start([])
	eq("G2-01", "it waits as the next choice: the same", [now(), FileAccess.file_exists(ModInfo.NEXT)], [original(), false])
	for n in ["Quest", "Empty"]:
		start(["--mod", n])
		eq("G2-01", "--mod %s: as with one that is not there, with a message" % n, [Array(ModInfo.names), SaveGame.dir, Array(ModFiles.roots), "There is no adventure in %s/mods/%s" % [place, n] in ModInfo.fault, "one folder too deep" in ModInfo.fault], [[], dir, [], true, n == "Quest"])
	eq("G2-01", "nothing has touched the saves of Quest", saves_there.call() == before, true)
	put_away(place + "/mods/Quest")
	mod("Quest", {"title": "My Quest 2"})
	eq("G2-01", "it lies right: the page starts it", start_on("Quest"), [1, "Quest", "STARTING MY QUEST 2 ...", []])
	ModInfo.choose("Quest")
	start([])
	eq("G2-01", "... with its saves", [now(), SaveGame.read_slot_card(1).name, saves_there.call() == before], [quest(), "QUEST   ", true])
	empty_folder()
	for part in ["data", "assets", "rm_tile_data", "custom_dungeon_graphics"]:
		fresh([["Quest/" + part, null]])
		write_text(ModInfo.LAST, "Quest")
		start([])
		var last := now()
		start(["--mod", "quest"])
		eq("G2-01", "an adventure made by hand with only %s: played as the last one and with --mod" % part, [last, now()], [quest(false), quest(false)])


## Somebody who closes the game early is no adventure that ends the program. it_ends is the last that the program does; it does not
## come so far when it crashes, or hangs and is ended.
func closed_early() -> void:
	fresh([["Quest", {}], ["Other", {}]])
	ModInfo.it_ends(3)
	eq("G2-03", "the original was closed: nothing is written down", FileAccess.file_exists(ModInfo.LAST), false)
	for case: Array in [["while its title came up", 1, 10], ["after half a second of its title", ModInfo.SURE - 1, 40], ["before the title was there", 0, 5], ["on the page of adventures, long after", 3, 100000]]:
		ModInfo.choose("Quest")
		start([])
		runs(case[1])
		ModInfo.it_ends(case[2])
		for i in 2:
			start([])
			eq("G2-03", "closed %s: start %d after that plays the adventure" % [case[0], i + 1], now(), quest(false))
			runs(case[1])
			ModInfo.it_ends(case[2])
	ModInfo.choose("Quest")
	start([])
	ModInfo.it_ends(600)
	start([])
	eq("G2-03", "its title never came and somebody closed the black window: the original, or he would have that window each time", now(), original())
	ModInfo.choose("Quest")
	start([])
	runs(3)
	ModInfo.choose("Other")
	ModInfo.it_ends(100)
	start([])
	eq("G2-03", "another one was chosen in the first moments: that one", [Array(ModInfo.names), ModInfo.chosen], [["Other"], true])
	start([])
	eq("G2-03", "... and it ends the program: the original, not the one before", now(), original())
	for args in [["--mod", "Other", "--trial"], ["--mod", "Other"], ["--mods=" + place], ["--edit"]]:
		write_text(ModInfo.LAST, "Quest")
		start(args)
		ModInfo.it_ends(3)
		eq("G2-03", "a start with %s ends: what is written there stays" % " ".join(args).replace(place, "FOLDER"), read_text(ModInfo.LAST), "Quest")


## A test runs with the folder of the player's own saves if nobody gives it another one: `godot -s tests/probe_x.gd`.
func test_programs() -> void:
	fresh([["Quest", {}], ["Other", {}]])
	for option in ["-s", "--script"]:
		for file in [ModInfo.NEXT, ModInfo.LAST]:
			write_text(file, "Quest")
			start([option, "res://tests/probe_ui.gd"])
			var page_there := AdventureSelect.can_open()
			runs()
			ModInfo.it_ends(3)
			eq("G2-02", "a program that %s starts plays the original, has no page of adventures, and leaves %s alone" % [option, file.get_file()], [now(), page_there, read_text(file)], [original(), false, "Quest"])
			if FileAccess.file_exists(file):
				DirAccess.remove_absolute(file)


## With an option that says itself what to play the choice is not used, and it stays: the start with the option can be a trial from
## the editor while the player's game is on its way to the next start.
func options() -> void:
	fresh([["Quest", {}], ["Other", {}]])
	for args in [["--mod", "Other"], ["--mod=Other"], ["--mods=" + place], ["--edit"], ["--edit", "Quest"], ["--mod", "Other", "--trial"], ["--trial"], ["--room=_WestA_3", "--play"]]:
		ModInfo.choose("Quest")
		start(args)
		eq("NEXT", "started with %s: the choice is not used and waits" % " ".join(args).replace(place, "FOLDER"), [ModInfo.names.has("Quest"), ModInfo.chosen, read_text(ModInfo.NEXT)], [false, false, "Quest"])
	start(["--home=" + place, "--frames=60", "--perf"])
	eq("NEXT", "options that say nothing about it change nothing", [now(), ModInfo.fixed], [quest(), false])


func saves() -> void:
	fresh([["Quest", {}]])
	var by_option := func() -> Array:
		start(["--mod", "Quest"])
		return now()
	var with_mod: Array = by_option.call()
	ModInfo.choose("Quest")
	start([])
	eq("SAVES", "chosen on the page it is the same as with --mod", now(), [with_mod[0], true] + with_mod.slice(2))
	empty_folder()
	SaveGame.register_slot(1, "QUEST   ", 1, {}, {1: 1, 2: 2})
	start([])
	empty_folder()
	eq("SAVES", "the original does not see the adventure's file", SaveGame.read_slot_card(1).created, false)
	SaveGame.register_slot(2, "LINK    ", 1, {}, {1: 1, 2: 2})
	ModInfo.choose("Quest")
	start([])
	eq("SAVES", "... nor the adventure that of the original", [SaveGame.read_slot_card(1).name, SaveGame.read_slot_card(2).created], ["QUEST   ", false])
	eq("SAVES", "the folder is there, for the first save", DirAccess.dir_exists_absolute("user://mods/Quest"), true)


func arguments() -> void:
	eq("AGAIN", "no arguments", Array(StartAgain.arguments([], [])), [])
	eq("AGAIN", "those of this start, the player's own behind --", Array(StartAgain.arguments(["a"], ["--home=C:/x y", "--perf"])), ["a", "--", "--home=C:/x y", "--perf"])
	eq("AGAIN", "... without --mod: something else was chosen", [Array(StartAgain.arguments(["--mod", "Quest", "a", "--mod=B c"], ["--mod", "--home=x", "--mods=y"])),
		Array(StartAgain.arguments(["a"], ["--mod", "B c"]))], [["a", "--", "--home=x", "--mods=y"], ["a"]])
	eq("AGAIN", "possible here", StartAgain.possible(), true)


# ------------------------------------------------------------------ the page
func when_it_appears() -> void:
	var with := func(mods: Array, args := []) -> bool:
		fresh(mods)
		start(args)
		return AdventureSelect.can_open()
	eq("PAGE", "no adventure, only the example, a folder that cannot be one: no page", [with.call([]), with.call([["example", {}]]), with.call([[".unpacking", {}], ["-x", {}]])], [false, false, false])
	eq("PAGE", "an adventure: the page", [with.call([["Quest", {}]]), with.call([["Quest", null], ["example", {}]])], [true, true])
	eq("PAGE", "... also when started with --mod", with.call([["Quest", {}]], ["--mod", "Quest"]), true)
	for args in [["--mods=" + place], ["--mod", "Quest", "--trial"], ["--edit"], ["--trial"], ["--room=_WestA_3"], ["--play"]]:
		eq("PAGE", "... but not when started with %s" % " ".join(args).replace(place, "FOLDER"), with.call([["Quest", {}]], args), false)
	fresh([["Quest", {}]])
	ModInfo.choose("Quest")
	start([])
	put_away(place + "/mods/Quest")
	eq("PAGE", "in an adventure that was chosen always: else nobody gets back to the original", AdventureSelect.can_open(), true)


func the_list() -> void:
	fresh([["b", {"title": "beta", "author": "Bo"}], ["z", {"title": "Alpha"}], ["example", {"title": "Example", "author": "ZALiA"}], ["c", {"author": "Cy"}], [".git", {"title": "no"}], ["-x", {"title": "no"}]])
	open_page()
	eq("LIST", "ZALiA first, then by title, big and small letters alike, the folder's name where there is no title; at the end the way to add one", titles(),
		["ZALIA", "ALPHA", "BETA", "C", "EXAMPLE"] + ([AdventureSelect.ADD] if AdventureSelect.can_add else []))
	eq("LIST", "who made it", page.entries.slice(0, 5).map(func(e: Dictionary) -> String: return e.small), ["THE ORIGINAL GAME", "", "BY BO", "BY CY", "BY ZALIA"])
	eq("LIST", "the cursor is on what runs, and that is said there", [page.cursor, texts().count(AdventureSelect.RUNNING)], [0, 1])
	ModInfo.choose("b")
	start([])
	open_page()
	eq("LIST", "... also in an adventure", [page.entries[page.cursor].name, texts().count(AdventureSelect.RUNNING)], ["b", 1])
	fresh([["one", {"title": "Twin"}], ["two", {"title": "TWIN", "author": "Bo"}], ["me", {"title": "ZALiA"}]])
	open_page()
	eq("LIST", "two with the same title: their folders tell them apart", page.entries.slice(0, 4).map(func(e: Dictionary) -> Array: return [e.title, e.small]),
		[["ZALIA", "THE ORIGINAL GAME"], ["TWIN", "IN MODS/ONE"], ["TWIN", "IN MODS/TWO, BY BO"], ["ZALIA", "IN MODS/ME"]])
	fresh([])
	open_page()
	eq("LIST", "no adventure at all (on a phone)", [titles()[0], page.cursor, outside()], ["ZALIA", 0, []])


func strange_words() -> void:
	fresh([["a", {"title": "Höhle", "author": "Jürgen \u202e<3"}], ["b", {"title": "B\nC", "author": 7}], ["c", {"title": "C" + "x".repeat(10000), "author": "y".repeat(10000)}],
		["d", "{ damaged"], ["e", ["E"]], ["f".repeat(60), {"title": 5}]])
	open_page()
	eq("WORDS", "letters that the font does not have", [page.entries[6].title, page.entries[6].small], ["HOHLE", "BY JURGEN ??3"])
	eq("WORDS", "a line break is a blank, a number is no author", [page.entries[1].title, page.entries[1].small], ["B C", ""])
	eq("WORDS", "a damaged mod.json or none: the folder's name", [titles().has("D"), titles().has("E")], [true, true])
	eq("WORDS", "long ones are cut", [page.entries[2].title, page.entries[2].small.length() <= AdventureSelect.SMALL_LETTERS], ["C" + "X".repeat(AdventureSelect.LETTERS - 4) + "...", true])
	eq("WORDS", "nothing runs out of the frame", outside(), [])


func steering() -> void:
	fresh([["a", {}], ["b", {}]])
	open_page()
	var last := page.entries.size() - 1
	push(DOWN)
	eq("KEYS", "down", page.cursor, 1)
	push(SELECT)
	eq("KEYS", "Select goes down too, as in the file select", page.cursor, 2)
	push(UP)
	push(UP)
	push(UP)
	eq("KEYS", "up over the first: the last", page.cursor, last)
	push(DOWN)
	eq("KEYS", "... and round again", [page.cursor, page.leave], [0, false])
	push(START, 1)
	eq("KEYS", "Start on what runs: back to the file select, nothing is written down and nothing starts", [page.leave, starts, FileAccess.file_exists(ModInfo.NEXT)], [true, [], false])
	open_page()
	push(JUMP, 1)
	eq("KEYS", "... the jump button does the same", page.leave, true)
	open_page()
	push(DOWN)
	push(PAD_B, 1)
	eq("KEYS", "B: back to the file select", page.leave, true)
	open_page()
	GameInput.keys_pressed[KEY_BACKSPACE] = true
	page.tick()
	GameInput.keys_pressed.clear()
	eq("KEYS", "... on the keyboard Backspace, as on the pages of RANDO", page.leave, true)
	page.open()
	push(START, 3)
	eq("KEYS", "as long as the page is still dark it takes no key", page.leave, false)


func many() -> void:
	fresh(range(30).map(func(i: int) -> Array: return ["m%02d" % i, {"title": "Quest %02d" % i, "author": "Somebody"}]))
	open_page()
	eq("LIST", "30 adventures", page.entries.size(), 31 + int(AdventureSelect.can_add))
	var marks := func() -> Array:
		var s := page.layout().filter(func(e: Dictionary) -> bool: return e.t == "spr").map(func(e: Dictionary) -> String: return e.s)
		return [s.has("spr_arrow_6_up"), s.has("spr_arrow_6_dwn")]
	eq("LIST", "at the top: there is more below", marks.call(), [false, true])
	var seen := []
	for i in page.entries.size():
		var e: Dictionary = page.entries[page.cursor]
		if not e.title in texts() or not outside().is_empty() or not page.fairy_y() in range(AdventureSelect.Y + 8, AdventureSelect.Y + AdventureSelect.ROWS * 8 - 8):
			seen.append(page.cursor)
		if i == 15:
			eq("LIST", "in the middle: above and below", marks.call(), [true, true])
		if i == page.entries.size() - 1:
			eq("LIST", "at the end: above", marks.call(), [true, false])
		push(DOWN)
	eq("LIST", "the line under the cursor is always in sight", [seen, page.cursor], [[], 0])
	push(UP)
	eq("LIST", "from the first up to the last", [page.cursor, marks.call()], [page.entries.size() - 1, [true, false]])
	ModInfo.choose("m20")
	start([])
	open_page()
	eq("LIST", "what runs is in sight at once", [page.entries[page.cursor].name, page.entries[page.cursor].title in texts()], ["m20", true])


func gone() -> void:
	fresh([["a", {}], ["b", {}]])
	open_page()
	push(DOWN)
	put_away(place + "/mods/a")
	push(START)
	eq("GONE", "its folder has disappeared while the page is open: it is said, and the list is read once more", [page.leave, starts, titles().has("A"), "'A' IS NOT THERE ANY MORE." == page.said, FileAccess.file_exists(ModInfo.NEXT)],
		[false, [], false, true, false])
	eq("GONE", "... in sight, inside the page", [" ".join(texts()).contains("NOT THERE ANY MORE"), outside()], [true, []])
	push(DOWN)
	eq("GONE", "... until the next key", page.said, "")
	fresh([["a", {}], ["b", {}]])
	ModInfo.choose("a")
	start([])
	put_away(place + "/mods/a")
	open_page()
	eq("GONE", "the one that runs has disappeared: the cursor is on the original, and choosing it starts again", [page.cursor, titles().has("A"), texts().count(AdventureSelect.RUNNING)], [0, false, 0])
	push(START, 60)
	eq("GONE", "...", [starts.size(), read_text(ModInfo.NEXT), page.leave], [1, ModInfo.ORIGINAL, false])
	starts.clear()


## Start on the folder `n` of mods, and what comes of it
func start_on(n: String) -> Array:
	starts.clear()
	ModInfo.forget_choice()
	open_page()
	page.stand_on(n)
	eq("G2-01", "(%s stands on the page)" % n.left(20), page.entries[page.cursor].name, n)
	push(START, 60)
	var out := [starts.size(), read_text(ModInfo.NEXT), page.said, outside()]
	starts.clear()
	ModInfo.forget_choice()
	return out


## Unpacked by hand in the wrong way: the game would start again and be the original.
func not_an_adventure() -> void:
	fresh([["Quest/Quest", {"title": "My Quest"}], ["Pack/Mine", null], ["Photos/2026", null], ["Deep/a/b", {}], ["Empty", null], ["Good", {}]])
	write_text(place + "/mods/Quest/how to play Quest.txt", "x")
	mod("Pack/Mine/rm_tile_data", null)
	write_text(place + "/mods/Photos/a.png", "x")
	eq("G2-01", "\"Extract all\" of Windows makes a folder in a folder: not started, and it says what to do", start_on("Quest"),
		[0, "", "THE ADVENTURE LIES ONE FOLDER TOO DEEP. PUT WHAT IS IN MODS/QUEST/QUEST INTO MODS/QUEST.", []])
	eq("G2-01", "... the page goes on", [page.doing, page.leave], [AdventureSelect.Doing.LIST, false])
	eq("G2-01", "... and it can be seen", "ONE FOLDER TOO DEEP" in " ".join(texts()), true)
	push(DOWN)
	eq("G2-01", "... until the next key", page.said, "")
	eq("G2-01", "... also without mod.json, in a folder of another name", start_on("Pack"),
		[0, "", "THE ADVENTURE LIES ONE FOLDER TOO DEEP. PUT WHAT IS IN MODS/PACK/MINE INTO MODS/PACK.", []])
	for n in ["Photos", "Deep", "Empty"]:
		eq("G2-01", "nothing for the game in %s: not started, and said" % n, start_on(n), [0, "", "THERE IS NO ADVENTURE IN MODS/%s: NO MOD.JSON, AND NO FOLDER SUCH AS DATA OR ASSETS." % n.to_upper(), []])
	var long := "Ü" + "x".repeat(59)
	fresh([[long + "/" + long, {}], ["y".repeat(60), null]])
	for n in [long, "y".repeat(60)]:
		var got := start_on(n)
		eq("G2-01", "long names: inside the page, with the letters that there are", [got[0], got[3], AdventureSelect.plain(got[2]) == got[2]], [0, [], true])
	fresh([["__MACOSX/Quest", null], ["example", {}]])
	eq("G2-01", "what a Mac adds to a zip is no adventure: no page, and the editor does not list it", [AdventureSelect.can_open(), Array(ModInfo.all())], [false, ["example"]])
	mod("Quest", {})
	open_page()
	eq("G2-01", "... nor does the page", titles().slice(0, 3) + [page.entries.size() - int(AdventureSelect.can_add)], ["ZALIA", "EXAMPLE", "QUEST", 3])


## Whatever can be played goes on being offered and started.
func what_can_be_played() -> void:
	fresh([["Only words", {}], ["Damaged", "{ x"]])
	for n in ["Only words", "Damaged"]:
		eq("G2-01", "%s: a mod.json is enough" % n, start_on(n), [1, n, "STARTING %s ..." % n.to_upper(), []])
	for f: String in ["rm_tile_data/WestA/WestA_1.json", "ow_tile_data/OvrwA_00.json", "data/enemies.json", "assets/enemies/x.png", "assets/music/x.ogg", "custom_playercharacter_graphics/Zoe_Me.png", "custom_dungeon_graphics/Moss_Me.png"]:
		fresh([["By hand", null]])
		mod("By hand/" + f.get_base_dir(), null)
		write_text(place + "/mods/By hand/" + f, "{}")
		eq("G2-01", "made by hand without mod.json, with only %s: it starts" % f, start_on("By hand"), [1, "By hand", "STARTING BY HAND ...", []])
	fresh([])
	var p := ModProject.new()
	eq("G2-01", "one that the editor has just made: it starts", [p.open("Made"), start_on("Made")], ["", [1, "Made", "STARTING MADE ...", []]])
	fresh([])


func starting() -> void:
	fresh([["Quest", {"title": "My Quest"}]])
	open_page()
	push(DOWN)
	push(START, 1)
	eq("START", "another one: the page says so. Nothing is written down yet: the window can still be closed", [FileAccess.file_exists(ModInfo.NEXT), "STARTING MY QUEST ..." in " ".join(texts()), outside()], [false, true, []])
	eq("START", "... for a moment, before the program ends", starts, [])
	for i in 10:
		push(START)
		push(PAD_B)
		push(DOWN)
	push(NONE, 120)
	eq("START", "... it is asked for once, whatever is pressed", [starts.size(), page.leave, page.entries[page.cursor].name, read_text(ModInfo.NEXT)], [1, false, "Quest", "Quest"])
	starts.clear()
	start([])
	open_page()
	push(UP)
	push(START, 60)
	eq("START", "in the adventure: back to the original", [ModInfo.names, page.entries[0].name, starts.size(), FileAccess.file_exists(ModInfo.NEXT), read_text(ModInfo.NEXT)], [PackedStringArray(["Quest"]), "", 1, true, ModInfo.ORIGINAL])
	starts.clear()
	start([])
	eq("START", "... it starts", now(), original(true))
	StartAgain.not_on = ["windows"]
	open_page()
	push(DOWN)
	push(START, 60)
	eq("START", "where the program cannot start itself: the player has to, and the choice waits", [starts, page.said, read_text(ModInfo.NEXT), outside()], [[], "START THE GAME AGAIN TO PLAY MY QUEST.", "Quest", []])
	push(UP)
	push(START, 1)
	eq("START", "... if he goes on with what runs after all, the choice is taken back", [page.leave, FileAccess.file_exists(ModInfo.NEXT)], [true, false])
	StartAgain.not_on = ["web", "ios"]
	DirAccess.make_dir_absolute(ModInfo.NEXT)
	open_page()
	push(DOWN)
	push(START, 60)
	eq("START", "the name cannot be written down: said, and nothing starts", [starts, "CANNOT BE WRITTEN" in page.said, outside(), page.doing], [[], true, [], AdventureSelect.Doing.LIST])
	push(DOWN)
	StartAgain.not_on = ["windows"]
	push(UP)
	push(START, 60)
	eq("START", "... also where the player has to start it", [starts, "CANNOT BE WRITTEN" in page.said, page.entries[page.cursor].name], [[], true, "Quest"])
	StartAgain.not_on = ["web", "ios"]
	DirAccess.remove_absolute(ModInfo.NEXT)
	page.free()


# ------------------------------------------------------------------ in the game
## The game from its first frame
func begin() -> void:
	if m != null:
		m.queue_free()
		await process_frame
	m = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	m.set_physics_process(false)
	for i in 20:
		step(m)


func mode() -> String:
	return m._MODE_NAMES[m.mode]


## A key pressed and let go, a frame each
func hit(k: Key) -> void:
	key(k, true)
	step(m)
	key(k, false)
	step(m)


func hit_b() -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = JOY_BUTTON_B
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		step(m)


func until_main() -> void:
	for i in 60:
		if m._fsel != null and m._fsel.state == FileSelect.STATE_MAIN and not m._fsel.covered:
			return
		step(m)


func from_the_title() -> void:
	fresh([["Quest", {"title": "My Quest"}]])
	empty_folder()
	GameInput.force_pads = [0]
	await begin()
	eq("WAY", "the game begins with the title", mode(), "TITLE")
	hit(KEY_ENTER)
	eq("WAY", "Start: the file select, also with an adventure in mods", [mode(), m._title, m._adventures, m._fsel != null, m._music_theme], ["FILE_SELECT", null, null, true, "_FileSelect"])
	until_main()
	var f: FileSelect = m._fsel
	var song: AudioStream = m.music_player.stream
	eq("WAY", "with a free slot SELECT looks as ever", f.adventure_hint(), [])
	hit(KEY_BACKSPACE)
	eq("WAY", "Backspace there: the page, over the file select, and the music goes on", [mode(), m._fsel == f, f.visible, m.music_player.stream == song], ["ADVENTURES", true, false, true])
	eq("WAY", "Escape and the pad's combination end the program here as on the title", m._quit_ctx(), QuitAppMenu.Ctx.QUIT_APP)
	step(m, 20)
	esc_in_the_other_window()
	hit_b()
	eq("WAY", "B: SELECT again", [mode(), m._adventures, m._fsel == f, f.visible, f.state], ["FILE_SELECT", null, true, true, FileSelect.STATE_MAIN])
	hit_b()
	eq("WAY", "B opens it too", mode(), "ADVENTURES")
	step(m, 20)
	hit(KEY_ENTER)
	eq("WAY", "Start on ZALiA: SELECT again", [mode(), m._fsel == f, f.state], ["FILE_SELECT", true, FileSelect.STATE_MAIN])
	hit(KEY_ENTER)
	step(m, 30)
	eq("WAY", "(REGISTER is open)", f.state, FileSelect.STATE_REGISTER)
	hit_b()
	eq("WAY", "... where B still belongs to the name", [mode(), f.name_pos], ["FILE_SELECT", 1])
	for case in [[2, []], [2, [["example", {}]]], [3, [["Quest", {}]]], [3, []], [3, [["example", {}]]]]:
		fresh(case[1])
		empty_folder()
		for n in case[0]:
			SaveGame.register_slot(n + 1, "LINK    ", 1, {}, {1: 1, 2: 2})
		await begin()
		hit(KEY_ENTER)
		until_main()
		var h: Array = m._fsel.adventure_hint()
		eq("WAY", "%d files, %d adventures: SELECT names the button only if nobody gets to REGISTER" % [case[0], case[1].size()], h.map(func(e: Dictionary) -> String: return e.s),
			["XBOX-B/BACKSPACE: CHOOSE AN ADVENTURE"] if case[0] == 3 and case[1] == [["Quest", {}]] else [])
		hit_b()
		hit(KEY_BACKSPACE) if mode() == "FILE_SELECT" else step(m)
		eq("WAY", "... and B leads to the page only if there is something to choose", mode(), "ADVENTURES" if case[1] == [["Quest", {}]] else "FILE_SELECT")
	empty_folder()
	GameInput.force_pads = []


## From the title to REGISTER, the cursor on the row under the name
func to_the_row() -> void:
	step(m, 20)
	if mode() == "TITLE":
		hit(KEY_ENTER)
	until_main()
	hit(KEY_ENTER)
	step(m, 30)
	hit(KEY_ENTER)                             # the first letter: A
	hit(KEY_T)


func row() -> Array:
	return m._fsel.register_adventure_row().filter(func(e: Dictionary) -> bool: return e.x >= FileSelect.NAME_X2).map(func(e: Dictionary) -> String: return e.s)


func hint() -> String:
	return " ".join(m._fsel.register_adventure_row().filter(func(e: Dictionary) -> bool: return e.x < FileSelect.NAME_X2).map(func(e: Dictionary) -> String: return e.s))


## The user's words: a new option called Adventure above Rando. Default is ZALIA. Confirm on it leads to the page if another
## adventure exists beside the example.
func from_register() -> void:
	GameInput.force_pads = [0]
	for case in [["no adventure", []], ["only the example", [["example", {}]]]]:
		fresh(case[1])
		empty_folder()
		await begin()
		to_the_row()
		eq("ROW", "%s: ADVENTURE ZALIA stands above RANDO" % case[0], [mode(), m._fsel.register_cursor, row(), FileSelect.ADVENTURE_Y < FileSelect.RANDO_TEXT_Y],
			["FILE_SELECT", FileSelect.ROW_ADVENTURE, ["ADVENTURE", "ZALIA"], true])
		hit(KEY_ENTER)
		hit(KEY_SPACE)
		step(m, 5)
		eq("ROW", "... Start and Jump do nothing there, and it says why", [mode(), m._fsel.state, "NO OTHER ONE" in hint()], ["FILE_SELECT", FileSelect.STATE_REGISTER, true])
	fresh([["Quest", {"title": "My Quest"}], ["example", {"title": "Example"}]])
	empty_folder()
	await begin()
	to_the_row()
	var f: FileSelect = m._fsel
	f.rando.s[HardMode.SETTING] = 1
	var seeds: Dictionary = f.rando.seeds.duplicate()
	eq("ROW", "with one: ADVENTURE ZALIA, and that Start leads on", [row(), "CHOOSE ANOTHER" in hint()], [["ADVENTURE", "ZALIA"], true])
	hit(KEY_ENTER)
	step(m, 20)
	eq("ROW", "Start: the page, the cursor on ZALiA", [mode(), m._adventures.cursor, titles_of(m._adventures), f.visible], ["ADVENTURES", 0, ["ZALIA", "EXAMPLE", "MY QUEST"], false])
	hit_b()
	step(m, 5)
	eq("ROW", "B: REGISTER again, with the name, the seeds and the difficulty", [mode(), m._adventures, m._fsel == f, f.visible, f.state, f.register_cursor, f.names[0], f.rando.seeds == seeds, f.rando.s[HardMode.SETTING]],
		["FILE_SELECT", null, true, true, FileSelect.STATE_REGISTER, FileSelect.ROW_ADVENTURE, "A       ", true, 1])
	hit(KEY_ENTER)
	step(m, 20)
	hit(KEY_ENTER)
	step(m, 5)
	eq("ROW", "ZALiA, which runs: REGISTER again too", [mode(), m._fsel == f, f.register_cursor], ["FILE_SELECT", true, FileSelect.ROW_ADVENTURE])
	hit(KEY_T)
	eq("ROW", "the row under it is RANDO", f.register_cursor, FileSelect.ROW_RANDO)
	hit(KEY_UP)
	hit(KEY_ENTER)
	step(m, 20)
	hit(KEY_UP)
	step(m, 20)
	starts.clear()
	hit(KEY_ENTER)
	step(m, 60)
	eq("ROW", "another one: the game starts again with it", [starts.size(), read_text(ModInfo.NEXT)], [1, "Quest"])
	start([])
	empty_folder()                             # that of the adventure
	await begin()
	to_the_row()
	eq("ROW", "... and there the row has its title", [m._fsel.state, m._fsel.register_cursor, row()], [FileSelect.STATE_REGISTER, FileSelect.ROW_ADVENTURE, ["ADVENTURE", "MY QUEST"]])
	start(["--mod", "Quest"])
	await begin()
	to_the_row()
	eq("ROW", "started with --mod: the row has its title", [m._fsel.state, m._fsel.register_cursor, row()], [FileSelect.STATE_REGISTER, FileSelect.ROW_ADVENTURE, ["ADVENTURE", "MY QUEST"]])
	hit(KEY_ENTER)
	step(m, 20)
	eq("ROW", "... and leads to the page", [mode(), m._adventures.entries[m._adventures.cursor].name], ["ADVENTURES", "Quest"])
	hit_b()
	for args in [["--mods=" + place], ["--mod", "Quest", "--trial"]]:
		start(args)
		eq("ROW", "not with %s" % args[-1].replace(place, "FOLDER"), AdventureSelect.can_open(), false)
		empty_folder()
		await begin()
		to_the_row()
		eq("G2-05", "... and the row says why: there is another one, but not in this start", ["NO OTHER ONE" in hint(), "START THE GAME BY ITSELF TO CHOOSE ANOTHER ONE" in hint()], [false, true])
		var left: Array = m._fsel.register_adventure_row().filter(func(e: Dictionary) -> bool: return e.x < FileSelect.NAME_X2)
		eq("G2-05", "... inside the space on the left", [left.map(func(e: Dictionary) -> int: return e.x + e.s.length() * 6).max() <= FileSelectRando.DESC_XR, left.map(func(e: Dictionary) -> int: return e.y).max() < 128], [true, true])
		hit(KEY_ENTER)
		step(m, 5)
		eq("G2-05", "... Start does nothing there", mode(), "FILE_SELECT")
	fresh([["Quest", {"title": "W".repeat(60)}]])
	ModInfo.choose("Quest")
	start([])
	await begin()
	to_the_row()
	var right: int = m._fsel.register_adventure_row().filter(func(e: Dictionary) -> bool: return e.x >= FileSelect.NAME_X2).map(func(e: Dictionary) -> int: return e.x + e.s.length() * 8).max()
	eq("ROW", "a long title ends inside the picture (x %d)" % right, right <= 472, true)
	fresh([["Quest", {"title": "My Quest"}]])
	starts.clear()
	GameInput.force_pads = []


func titles_of(p: AdventureSelect) -> Array:
	return p.entries.filter(func(e: Dictionary) -> bool: return e.title != AdventureSelect.ADD).map(func(e: Dictionary) -> String: return e.title)


## The second program: `chosen` is what ModFiles.boot found
func after_the_restart() -> void:
	ModInfo.choose("Quest")
	start([])
	TitleScreen.mask_armed = true
	await begin()
	eq("AGAIN", "after a choice the file select comes, without the title", [mode(), m._title, get_root().title], ["FILE_SELECT", null, "My Quest"])
	until_main()
	hit(KEY_BACKSPACE)
	step(m, 20)
	eq("AGAIN", "... from there back to the page, the cursor on the adventure", [mode(), m._adventures.entries[m._adventures.cursor].name], ["ADVENTURES", "Quest"])
	hit(KEY_BACKSPACE)
	step(m, 20)
	eq("AGAIN", "... and to the file select again", [mode(), m._fsel.state], ["FILE_SELECT", FileSelect.STATE_MAIN])
	hit(KEY_BACKSPACE)
	step(m, 20)
	hit(KEY_UP)
	step(m, 60)
	hit(KEY_ENTER)
	step(m, 60)
	eq("AGAIN", "ZALiA from there: asked for once", [starts.size(), read_text(ModInfo.NEXT), mode()], [1, ModInfo.ORIGINAL, "ADVENTURES"])
	starts.clear()
	start([])
	await begin()
	eq("AGAIN", "... and its file select comes at once too", [mode(), get_root().title, SaveGame.dir], ["FILE_SELECT", "ZALiA", dir])
	fresh([["Quest", {"title": "A\nB" + "x".repeat(10000)}]])
	ModInfo.choose("Quest")
	start([])
	await begin()
	m.goto_title()
	eq("AGAIN", "the title after that comes without the bars of the program's first one", [mode(), m._title.mask_state], ["TITLE", 0])
	eq("WORDS", "the title of the window: one line, not too long", get_root().title, "A B" + "x".repeat(ModInfo.LINE - 3))
	m.queue_free()
	m = null
	await process_frame


## The program itself, with ModFiles.boot as its first service does it
func whole_program() -> void:
	fresh([["Quest", {"title": "My Quest"}]])
	mod("Quest/data", null)
	write_text(place + "/mods/Quest/data/enemies.json", '{"MyOwn": {"hp": 1}}')
	var go := func(args: Array) -> Array:
		var out := []
		var rc := OS.execute(OS.get_executable_path(), PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60"] + args + ["--", "--home=" + place, "--frames=60"]), out, true)
		return [rc, "BOOT -> TITLE" in out[0], "BOOT -> FILE_SELECT" in out[0], "SCRIPT ERROR" in out[0], FileAccess.file_exists(ModInfo.NEXT), "enemies.json is used" in read_text(place + "/mods/Quest/mod_log.txt")]
	ModInfo.choose("Quest")
	eq("AGAIN", "the whole program after a choice: its file select, with the tables of the adventure", go.call([]), [0, false, true, false, false, true])
	DirAccess.remove_absolute(place + "/mods/Quest/mod_log.txt")
	eq("AGAIN", "... the start after that: the title of the adventure, with its tables", go.call([]), [0, true, false, false, false, true])
	eq("AGAIN", "... and once more", go.call([]), [0, true, false, false, false, true])
	DirAccess.remove_absolute(place + "/mods/Quest/mod_log.txt")
	ModInfo.choose("")
	eq("AGAIN", "... the original was chosen: its file select", go.call([]), [0, false, true, false, false, false])
	eq("AGAIN", "... and after that its title", go.call([]), [0, true, false, false, false, false])
	ModInfo.choose("Quest")
	eq("AGAIN", "... --mod NAME goes to the title as always, the choice waits", go.call(["--mod", "Quest"]), [0, true, false, false, true, true])
	ModInfo.forget_choice()
	var exe := OS.get_executable_path()
	var project := ProjectSettings.globalize_path("res://")
	write_text(ModInfo.LAST, "Quest")
	var out := []
	var rc := OS.execute(exe, ["--headless", "--path", project, "--fixed-fps", "60", "--", "--home=" + place, "--frames=9"], out, true)
	eq("G2-03", "the whole program with the last adventure, closed at once: it stays the last one", [rc, "BOOT -> TITLE" in out[0], read_text(ModInfo.LAST)], [0, true, "Quest"])
	var pid := OS.create_process(exe, ["--headless", "--path", project, "--", "--home=" + place])
	for i in 6000:
		if not FileAccess.file_exists(ModInfo.LAST):
			break
		OS.delay_msec(5)
	OS.kill(pid)                               # as if it had crashed: it has just taken the name
	while OS.is_process_running(pid):
		OS.delay_msec(20)
	eq("G2-03", "... ended in the middle of its start, as by a crash: forgotten", FileAccess.file_exists(ModInfo.LAST), false)
	write_text(ModInfo.LAST, "Quest")
	write_text(place + "/probe.gd", "extends SceneTree\n\n\nfunc _init() -> void:\n\t_go.call_deferred()\n\n\nfunc _go() -> void:\n\tprint(\"PLAYS \", ModInfo.names, ModFiles.roots, SaveGame.dir)\n\tquit()\n")
	out = []
	OS.execute(exe, ["--headless", "--path", project, "-s", place + "/probe.gd", "--", "--home=" + place], out, true)
	eq("G2-02", "a plain test program: the original, and the last adventure stays the last one", ["PLAYS [][]user://\n" in out[0].replace("\r", ""), read_text(ModInfo.LAST)], [true, "Quest"])
	DirAccess.remove_absolute(ModInfo.LAST)


# ------------------------------------------------------------------ adding one
func zip_of(files: Dictionary, at := "") -> String:
	at = place + "/new.zip" if at == "" else at
	var z := ZIPPacker.new()
	z.open(at)
	for f: String in files:
		z.start_file(f)
		z.write_file(files[f] if files[f] is PackedByteArray else str(files[f]).to_utf8_buffer())
		z.close_file()
	z.close()
	return at


## On the last line, Start: the window for the file is open
func pick() -> void:
	push(NONE, 12)
	page.cursor = page.entries.size() - 1
	push(START)


## The window answers, and the page works until it wants something again. Returns what was seen meanwhile
func give(files: Array, until := -1) -> Array:
	answer_file.call(not files.is_empty(), PackedStringArray(files), 0)
	return await work(until)


func work(until := -1) -> Array:
	var seen := []
	for i in 2000:
		if not outside().is_empty():
			seen.append(["outside", outside()])
		if page.doing in [AdventureSelect.Doing.LIST, AdventureSelect.Doing.ASKING, until]:
			break
		var words := " ".join(texts())
		if not words in seen:
			seen.append(words)
		await process_frame
		push(NONE, 1)
	push(NONE, AdventureSelect.QUIET + 2)
	return seen


func in_mods() -> Array:
	var d := DirAccess.open(place + "/mods")
	d.include_hidden = true
	return Array(d.get_directories()) + Array(d.get_files())


func adding() -> void:
	AdventureSelect.can_add = true
	fresh([["Quest", {"title": "My Quest"}]])
	open_page()
	eq("ADD", "the last line", titles(), ["ZALIA", "MY QUEST", AdventureSelect.ADD])
	pick()
	eq("ADD", "Start on it: the window for a file, and nothing on the page can be pressed", [page.doing, page.said, page.keys_line(), outside()], [AdventureSelect.Doing.PICKING, "CHOOSE THE ZIP IN THE WINDOW THAT HAS OPENED.", "", []])
	for k in [START, JUMP, PAD_B, DOWN, SELECT]:
		push(k)
	eq("ADD", "... although a pad goes on sending", [page.doing, page.cursor, page.leave], [AdventureSelect.Doing.PICKING, 2, false])
	await give([])
	eq("ADD", "nothing was chosen: as before", [page.doing, page.cursor, page.said, in_mods()], [AdventureSelect.Doing.LIST, 2, "", ["Quest"]])
	var noise := Crypto.new().generate_random_bytes(3 << 20)
	var files := {"how to play New.txt": "x", "New/mod.json": '{"title": "A new one", "author": "Jo"}', "New/notes.txt": "x"}
	for i in 30:
		files["New/assets/%d.png" % i] = noise
	pick()
	var seen := await give([zip_of(files)])
	eq("ADD", "it is unpacked, in many pictures, with how far it is", [seen.size() > 4, "UNPACKING ..." in seen[0], "0 %" in seen[0], AdventureSelect.BACK_KEYS + "STOP" in seen[0]], [true, true, true, true])
	eq("ADD", "it is there, the cursor is on it", [in_mods(), page.entries[page.cursor].title, page.entries[page.cursor].small, texts().has("A NEW ONE")], [["New", "Quest"], "A NEW ONE", "BY JO", true])
	eq("ADD", "... the page says so, and that a file was left out", [page.said, outside()], ["ADDED: A NEW ONE. A FILE IN THE ZIP IS NOT FOR THE GAME AND WAS LEFT OUT.", []])
	push(START, 60)
	eq("ADD", "... and Start plays it", [starts.size(), read_text(ModInfo.NEXT)], [1, "New"])
	starts.clear()
	start([])
	open_page()
	pick()
	files["Later/mod.json"] = "{}"
	for f: String in files.keys():
		if f.begins_with("New/"):
			files[f.replace("New/", "Later/")] = files[f]
			files.erase(f)
	await give([zip_of(files)], AdventureSelect.Doing.UNPACKING)
	await process_frame
	push(NONE, 1)
	eq("ADD", "(in the middle of it)", [page.doing, in_mods().has(".unpacking")], [AdventureSelect.Doing.UNPACKING, true])
	push(START)
	push(DOWN)
	push(PAD_B)
	eq("ADD", "B stops it: nothing is left", [page.doing, page.said, in_mods(), page.leave], [AdventureSelect.Doing.LIST, "STOPPED. NOTHING WAS ADDED.", ["New", "Quest"], false])
	pick()
	await give([zip_of(files)], AdventureSelect.Doing.UNPACKING)
	await process_frame
	push(NONE, 1)
	page.free()
	page = null
	eq("ADD", "the program ends in the middle of it: nothing is left", in_mods(), ["New", "Quest"])
	mod(".unpacking", null)
	write_text(AdventureSelect.COPY, "x")
	open_page()
	eq("ADD", "it was cut off in the middle of it: the next visit clears up", [in_mods(), FileAccess.file_exists(AdventureSelect.COPY)], [["New", "Quest"], false])
	pick()
	zip_of({"Phone/mod.json": '{"title": "Phone"}', "Phone/assets/x.png": noise}, "user://picked.zip")
	seen = await give(["user://picked.zip"])
	eq("ADD", "a phone gives an address and no file: it is read into a copy first, which goes away", [page.said, in_mods(), "READING THE ZIP" in seen[0], FileAccess.file_exists(AdventureSelect.COPY)],
		["ADDED: PHONE.", ["New", "Phone", "Quest"], true, false])
	pick()
	await give(["content://nothing/there"])
	eq("ADD", "... an address that leads to nothing", [page.said, FileAccess.file_exists(AdventureSelect.COPY)], [Unpacker.NO_FILE, false])
	AdventureSelect.picker = func(_then: Callable) -> Error: return ERR_UNAVAILABLE
	pick()
	eq("ADD", "the window does not open: said", [page.doing, "NO FILE CAN BE CHOSEN" in page.said, outside()], [AdventureSelect.Doing.LIST, true, []])
	AdventureSelect.picker = func(then: Callable) -> Error:
		answer_file = then
		return OK


## One of this name is there
func adding_again() -> void:
	fresh([["Quest", {"title": "My Quest"}], ["Other", {}]])
	ModInfo.choose("Quest")
	start([])
	open_page()
	var zip := zip_of({"quest/mod.json": '{"title": "My Quest 2"}'})
	pick()
	await give([zip])
	eq("AGAIN", "it asks, NO first", [page.doing, page.yes, page.fairy_y(), outside()], [AdventureSelect.Doing.ASKING, false, AdventureSelect.ASK_Y + 5, []])
	var words := " ".join(texts())
	eq("AGAIN", "... about the one that is there, by its title and its folder, and what becomes of its saves", ["MY QUEST IN MODS/QUEST IS THERE ALREADY. REPLACE IT?" in words, "ITS SAVES STAY. THE OLD ONE GOES INTO THE RECYCLE BIN." in words], [true, true])
	Unpacker.has_bin = func(folder: String) -> bool:
		asked.append(folder)
		return false
	words = " ".join(texts())
	eq("AGAIN", "... where there is no recycle bin", ["ITS SAVES STAY. THE OLD ONE STAYS AS QUEST (OLD)." in words, "RECYCLE" in words, asked[0]], [true, false, place + "/mods/Quest"])
	mod("Quest (old)", {})
	eq("AGAIN", "... by the name that it will have", "STAYS AS QUEST (OLD 2)." in " ".join(texts()), true)
	put_away(place + "/mods/Quest (old)")
	Unpacker.has_bin = Unpacker._has_bin
	push(START)
	eq("AGAIN", "no: as it was", [page.doing, page.said, ModInfo.about(place + "/mods/Quest").title], [AdventureSelect.Doing.LIST, "NOTHING WAS CHANGED.", "My Quest"])
	pick()
	await give([zip])
	push(DOWN)
	push(PAD_B)
	eq("AGAIN", "B is no as well", [page.doing, ModInfo.about(place + "/mods/Quest").title, page.leave], [AdventureSelect.Doing.LIST, "My Quest", false])
	page.stand_on("Quest")
	push(START, 1)
	eq("AGAIN", "(what runs goes on)", [page.leave, starts], [true, []])
	open_page()
	pick()
	await give([zip])
	push(SELECT)
	eq("AGAIN", "YES under the cursor", [page.yes, page.fairy_y() > AdventureSelect.ASK_Y + 5], [true, true])
	push(START)
	await work()
	eq("AGAIN", "yes: the new one is in its place, with the capital letters of the old", [in_mods(), page.said, page.entries[page.cursor].name], [["Other", "Quest"], "ADDED: MY QUEST 2.", "Quest"])
	open_page()
	push(START, 60)
	eq("AGAIN", "... and as it is the one that runs, choosing it starts the program again", [starts.size(), read_text(ModInfo.NEXT), page.leave], [1, "Quest", false])
	starts.clear()
	open_page()
	push(UP)
	push(PAD_B, 60)
	eq("AGAIN", "... and so does B: nobody plays on with half of the old one", [starts.size(), read_text(ModInfo.NEXT), page.leave], [1, "Quest", false])
	starts.clear()
	AdventureSelect.renewed = false            # a new program does not know of it
	fresh([["x".repeat(60), {"title": "W".repeat(300)}]])
	open_page()
	pick()
	await give([zip_of({"x".repeat(60) + "/mod.json": "{}"})])
	eq("AGAIN", "long names: the question stays in the frame", [page.doing, outside()], [AdventureSelect.Doing.ASKING, []])
	Unpacker.has_bin = func(_folder: String) -> bool: return false
	var lines := page.layout().filter(func(e: Dictionary) -> bool: return e.t == "text" and e.y < AdventureSelect.KEYS_Y and e.y > AdventureSelect.Y)
	eq("AGAIN", "... with the name of the old one too, and nothing lies over NO", [outside(), "STAYS AS XXXX" in " ".join(texts()), lines.filter(func(e: Dictionary) -> bool: return e.y > AdventureSelect.ASK_Y - 8).map(func(e: Dictionary) -> String: return e.s)], [[], true, ["NO", "YES"]])
	Unpacker.has_bin = Unpacker._has_bin
	push(PAD_B)


func adding_faults() -> void:
	fresh([["Quest", {}]])
	open_page()
	for f in [Unpacker.NO_FILE, Unpacker.NO_ZIP, Unpacker.DAMAGED, Unpacker.NO_ADVENTURE, Unpacker.UNSAFE, Unpacker.LOCKED, Unpacker.ODD, Unpacker.TWICE, Unpacker.FOLDERS, Unpacker.NO_FOLDER, Unpacker.BAD_NAME, Unpacker.TOO_LARGE % [99999, 9999, 5000, 500],
			Unpacker.NO_ROOM, Unpacker.NO_COPY, Unpacker.IN_USE % "X".repeat(60), Unpacker.NOT_EMPTY, Unpacker.GONE, Unpacker.TOO_DEEP, Unpacker.TOO_LONG, Unpacker.LIES_INSIDE, Unpacker.FILE_THERE % "X".repeat(60),
			AdventureSelect.ONE_TOO_DEEP % ["X".repeat(16), "X".repeat(16), "X".repeat(16)], AdventureSelect.NOTHING_IN_IT % "X".repeat(34), Unpacker.ASTRAY % ("X".repeat(50) + " (OLD)"), Unpacker.LARGE_FILE % ["X".repeat(140) + ".OGG", 4000, 100], "ADDED: " + "X".repeat(34) + "." + AdventureSelect.THE_OLD % ("X".repeat(50) + " (OLD 2)") + " 65000 FILES IN THE ZIP ARE NOT FOR THE GAME AND WERE LEFT OUT."]:
		page.said = f
		eq("FAULT", "fits below the frame, with letters that there are: %s" % f.left(30), [outside(), AdventureSelect.plain(f) == f], [[], true])
	pick()
	write_text(place + "/no.zip", "no zip at all")
	await give([place + "/no.zip"])
	eq("FAULT", "a file that is no zip: said, and the page goes on", [page.said, page.doing, in_mods()], [Unpacker.NO_ZIP, AdventureSelect.Doing.LIST, ["Quest"]])
	push(PAD_B, 1)
	eq("FAULT", "... with its keys", page.leave, true)
	page.free()
	page = null
	AdventureSelect.can_add = false


func words_on_the_page() -> void:
	fresh([["b", {"title": "Part 10"}], ["c", {"title": "Part 2"}], ["d", {"title": "part 1"}], ["e", {"title": "x".repeat(50)}]])
	open_page()
	eq("WORDS", "numbers in their order", titles().slice(0, 4), ["ZALIA", "PART 1", "PART 2", "PART 10"])
	page.stand_on("e")
	push(START)
	eq("WORDS", "a title that was cut: three points are enough", [page.said, AdventureSelect.full_stop(page.entries[page.cursor].title).ends_with("X..."), AdventureSelect.full_stop("A")], ["STARTING %s ..." % "X".repeat(31), true, "A."])
	eq("WORDS", "a letter and a sign of its own, as a folder can be called that a Mac has zipped", AdventureSelect.plain("Ho\u0308hle A\u030A"), "HOHLE A")
	eq("WORDS", "letters that are like others", AdventureSelect.plain("Größe – „Çà et là” Œuvre ’n Łódź 日"), "GROSSE - 'CA ET LA' OEUVRE 'N LODZ ?")
	starts.clear()
	page.free()
	page = null


## The window for the file is closed with Esc, and Esc held a little longer: the game goes on, and stays in full screen.
func esc_in_the_other_window() -> void:
	AdventureSelect.can_add = true
	m._adventures.read_list()
	m._adventures.cursor = m._adventures.entries.size() - 1
	hit(KEY_ENTER)
	eq("ESC", "the window for the file is open: nothing ends the program", [m._adventures.doing, m._quit_ctx()], [AdventureSelect.Doing.PICKING, QuitAppMenu.Ctx.NONE])
	OptionsMenu.fullscreen = true
	answer_file.call(false, PackedStringArray(), 0)
	step(m, 25)
	key(KEY_ESCAPE, true)
	step(m, 60)
	eq("ESC", "Esc is still down when it is closed", [mode(), m._adventures.doing, OptionsMenu.fullscreen, m._quit_ctx()], ["ADVENTURES", AdventureSelect.Doing.LIST, true, QuitAppMenu.Ctx.QUIT_APP])
	key(KEY_ESCAPE, false)
	step(m, 2)
	OptionsMenu.fullscreen = false
	AdventureSelect.can_add = false


## The old one does not go into the bin, or cannot come back: the page says where it is.
func adding_and_the_old_one() -> void:
	AdventureSelect.can_add = true
	var bin := Unpacker.trash
	Unpacker.trash = func(_what: String) -> Error: return FAILED
	fresh([["Quest", {"title": "Mine"}], ["Other", {}]])
	open_page()
	pick()
	var zip := zip_of({"Quest/mod.json": '{"title": "New"}', "Quest/notes.txt": "x"})
	await give([zip])
	push(DOWN)
	push(START)
	await work()
	eq("OLD", "the bin refuses: it is still there, in the list too", [page.said, in_mods(), titles(), page.entries[page.cursor].name, outside()],
		["ADDED: NEW. THE OLD ONE IS NOW IN MODS/Quest (old). A FILE IN THE ZIP IS NOT FOR THE GAME AND WAS LEFT OUT.", ["Other", "Quest", "Quest (old)"], ["ZALIA", "MINE", "NEW", "OTHER", AdventureSelect.ADD], "Quest", []])
	Unpacker.trash = bin
	fresh([["Quest", {"title": "Mine"}], ["Other", {}]])
	open_page()
	pick()
	await give([zip_of({"Quest/mod.json": '{"title": "New"}'})])
	page._new.step()
	var mods := place + "/mods"
	var new := FileAccess.open(mods + "/.unpacking/Quest/mod.json", FileAccess.READ)
	var t := Thread.new()
	t.start(func() -> FileAccess:              # another program has both open, the old one as soon as it has stepped aside
		for i in 8000:
			if FileAccess.file_exists(mods + "/Quest (old)/mod.json"):
				return FileAccess.open(mods + "/Quest (old)/mod.json", FileAccess.READ)
			OS.delay_usec(200)
		return null)
	push(DOWN)
	push(START)
	await work()
	var old: FileAccess = t.wait_to_finish()
	eq("OLD", "the new one cannot be put in place, nor the old one back: the list is as mods is now, the cursor on the old one", [old != null, page.said, titles(), page.entries[page.cursor].name, outside()],
		[true, Unpacker.ASTRAY % "Quest (old)", ["ZALIA", "MINE", "OTHER", AdventureSelect.ADD], "Quest (old)", []])
	new.close()
	if old != null:
		old.close()
	Unpacker.clear(mods)
