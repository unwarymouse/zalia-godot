extends "base.gd"
## OWN_ERRORS: a damaged zip makes the engine write an error into the log; script errors are counted here.
## An adventure out of a zip (core/unpacker.gd): what Packer packs, what people zip by hand, and what somebody means ill with.

const MAP := "rm_tile_data/WestA/WestA_1.json"
var place: String
var mods: String
var zip: String
var binned: Array = []                         # what went into the recycle bin
var bin_works := true


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	mods = place + "/mods"
	zip = place + "/x.zip"
	Unpacker.trash = func(what: String) -> Error:
		if not bin_works:
			return FAILED
		binned.append([what.get_file(), files(what)])
		Unpacker._remove(what)
		return OK
	fresh()
	what_packer_packs()
	by_hand()
	letters()
	letters_of_others()
	by_windows()
	bad_paths()
	near_to_written()
	bad_zips()
	too_much()
	half_way()
	one_that_is_there()
	in_use()
	links()
	bin_that_refuses()
	two_go_wrong()
	gone_meanwhile()
	in_the_way()
	too_deep()
	capitals()
	names_of_its_own()
	long_names()
	long_lists()
	signs()
	signs_apart()
	one_large_file()
	a_little_larger()
	by_tar()
	all_that_packer_packs()
	speed()
	eq("ZIP", "script errors", errs.script_errors, [])
	fresh()
	Unpacker._remove(place)
	Unpacker.trash = Callable()                # it would outlive this script, and the program would fall over it at its end


# ------------------------------------------------------------------ helpers
func fresh() -> void:
	Unpacker._remove(place)
	DirAccess.make_dir_recursive_absolute(mods)
	binned.clear()


## Every file and every empty folder below `dir`, hidden ones too -> its sum
func files(dir: String, at := "") -> Dictionary:
	var out := {}
	var d := DirAccess.open(dir.path_join(at))
	if d == null:
		return out
	d.include_hidden = true
	for f in d.get_files():
		out[at + f] = FileAccess.get_file_as_bytes(dir.path_join(at + f)).hex_encode().md5_text()
	for f in d.get_directories():
		var deep := files(dir, at + f + "/")
		out.merge(deep if not deep.is_empty() else {at + f + "/": ""})
	return out


func put(file: String, b: PackedByteArray) -> void:
	DirAccess.make_dir_recursive_absolute(file.get_base_dir())
	var f := FileAccess.open(file, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()


func n16(n: int) -> PackedByteArray:
	return PackedByteArray([n & 255, (n >> 8) & 255])


func n32(n: int) -> PackedByteArray:
	return n16(n) + n16(n >> 16)


## A zip, byte by byte. Of each file: [name, content, {packed: false, flags, method, sum, size, long, at, letters, behind, body}]
func zipped(list: Array, more := {}) -> PackedByteArray:
	var out := PackedByteArray()
	var dir := PackedByteArray()
	for e: Array in list:
		var how: Dictionary = e[2] if e.size() > 2 else {}
		var b: PackedByteArray = e[1] if e[1] is PackedByteArray else str(e[1]).to_utf8_buffer()
		var gz := (b if not b.is_empty() else PackedByteArray([0])).compress(FileAccess.COMPRESSION_GZIP)
		var sum := gz.decode_u32(gz.size() - 8) if not b.is_empty() else 0
		var pack: bool = how.get("packed", true) and not b.is_empty()
		var body: PackedByteArray = how.get("body", gz.slice(10, gz.size() - 8) if pack else b) + (how.get("behind", PackedByteArray()) as PackedByteArray)
		var letters: PackedByteArray = how.get("letters", str(e[0]).to_utf8_buffer())
		var head := n16(20) + n16(how.get("flags", 0x800)) + n16(how.get("method", 8 if pack else 0)) + n32(0) \
			+ n32(how.get("sum", sum)) + n32(how.get("long", body.size())) + n32(how.get("size", b.size())) + n16(letters.size())
		var at: int = how.get("at", out.size())
		out += n32(0x04034b50) + head + n16(4) + letters + n32(0) + body            # with four bytes more, as some zips have them
		dir += n32(0x02014b50) + n16(20) + head + n16(0) + n16(0) + n16(0) + n16(0) + n32(0) + n32(at) + letters
	var n: int = more.get("count", list.size())
	var note: PackedByteArray = more.get("comment", PackedByteArray())
	return out + dir + n32(0x06054b50) + n16(more.get("disk", 0)) + n16(0) + n16(n) + n16(n) + n32(more.get("long", dir.size())) \
		+ n32(more.get("at", out.size())) + n16(note.size()) + note


## Unpacks and puts it in its place. Returns the fault
func take(replace := false) -> String:
	var u := Unpacker.new()
	var fault := u.open(zip, mods)
	if fault == "":
		while u.step():
			pass
		fault = u.fault
	if fault == "":
		fault = u.finish(replace)
	last = u
	return fault

var last: Unpacker


## This zip is refused with this fault, and nothing in mods is other than before.
func refused(what: String, b: PackedByteArray, fault: String) -> void:
	put(zip, b)
	var before := files(place)
	eq("BAD", what, take(), fault)
	eq("BAD", "... nothing is left of it", files(place) == before, true)


## A small whole adventure with these files besides
func with(more: Array, how := {}) -> PackedByteArray:
	return zipped([["Quest/mod.json", "{}"], ["Quest/" + MAP, "x".repeat(500)]] + more, how)


# ------------------------------------------------------------------ good ones
func what_packer_packs() -> void:
	var from := place + "/made/Über 2"
	var noise := Crypto.new().generate_random_bytes(300000)
	for f: Array in [["mod.json", '{"title": "Ü"}'], ["readme.txt", "Hello"], [MAP, '{"a": 1}'], ["ow_tile_data/OvrwA_00.json", "{}"], ["ow_tile_data/OverworldData01.txt", "[]"], ["data/spawns.json", '{"rooms": {}}'],
			["assets/tilesets/Höhle ß.png", noise], ["assets/music/New.OGG", noise], ["assets/x.wav", noise], ["assets/100% leer.png", ""], ["assets/日本.png", "j"], ["custom_playercharacter_graphics/Zoe_Me.jpg", "z"],
			["custom_dungeon_graphics/Moss_Me.png", "m"], ["notes.txt", "stays here"]]:
		put(from.path_join(f[0]), f[1] if f[1] is PackedByteArray else str(f[1]).to_utf8_buffer())
	eq("ZIP", "(packed)", Packer.pack("Über 2", from, zip), "")
	var want := files(from)
	want.erase("notes.txt")
	eq("ZIP", "what Packer packs comes out byte for byte: every kind of file, umlauts, empty ones", [take(), files(mods + "/Über 2") == want, last.name, last.count, last.left_out], ["", true, "Über 2", 13, PackedStringArray()])
	eq("ZIP", "... and nothing else is in mods", [DirAccess.get_directories_at(mods), DirAccess.dir_exists_absolute(mods + "/.unpacking")], [PackedStringArray(["Über 2"]), false])
	Unpacker._remove(place)
	DirAccess.make_dir_recursive_absolute(place)
	put(zip, with([]))
	eq("ZIP", "mods is not there yet: it is made", [take(), DirAccess.get_directories_at(mods)], ["", PackedStringArray(["Quest"])])
	put(zip, with([], {}))
	Unpacker._remove(mods)
	var u := Unpacker.new()
	u.open(zip, mods)
	u.step()
	u.stop()
	eq("ZIP", "... and goes again if nothing comes of it", DirAccess.dir_exists_absolute(mods), false)


func by_hand() -> void:
	fresh()
	put(zip, with([["Quest/assets/a.png", "as it is".repeat(20000), {"packed": false}], ["Quest/assets/b.png", "", {"packed": false}], ["Quest/assets/c.png", "", {"method": 8}]]))
	eq("ZIP", "files that lie in it as they are, and empty ones", [take(), FileAccess.get_file_as_string(mods + "/Quest/assets/a.png") == "as it is".repeat(20000), FileAccess.get_size(mods + "/Quest/assets/b.png"), last.count], ["", true, 0, 5])
	fresh()
	put(zip, zipped([["Quest/", ""], ["Quest/mod.json", "{}"], ["__MACOSX/", ""], ["__MACOSX/Quest/._mod.json", "?"], ["Quest/.DS_Store", "?"], ["Quest/assets/.DS_Store", "?"], ["Quest/assets/a.png", "a"], ["__MACOSX/._Quest", "?"]]))
	eq("ZIP", "zipped on a Mac: what it adds is not worth a word", [take(), files(mods).keys(), last.left_out], ["", ["Quest/mod.json", "Quest/assets/a.png"], PackedStringArray()])
	fresh()
	put(zip, zipped([["quest-main/", ""], ["quest-main/.gitignore", "x"], ["quest-main/README.md", "x"], ["quest-main/license.txt", "L"], ["quest-main/mod.json", "{}"], ["quest-main/tools/x.png", "x"], ["quest-main/tools/run.gd", "x"]],
		{"comment": "0123456789012345678901234567890123456789".to_utf8_buffer()}))
	eq("ZIP", "from GitHub: with a comment, and with much that the game does not read", [take(), files(mods).keys(), last.left_out], ["", ["quest-main/license.txt", "quest-main/mod.json"], PackedStringArray([".gitignore", "README.md", "tools/x.png", "tools/run.gd"])])
	fresh()
	put(zip, zipped([["how to play Quest.txt", "x"], ["./Quest/mod.json", "{}"], ["Quest\\assets\\a.png", "a"], ["Quest/assets\\", ""]]))
	eq("ZIP", "with \\ between the folders, as an older PowerShell writes it, and with ./ before it", [take(), files(mods).keys()], ["", ["Quest/mod.json", "Quest/assets/a.png"]])


## Names in the letters of old programs
func letters() -> void:
	fresh()
	put(zip, zipped([["", "{}", {"flags": 0, "letters": "Höhle/mod.json".to_utf8_buffer()}], ["", "a", {"flags": 0, "letters": "Höhle/assets/日本 é.png".to_utf8_buffer()}]]))
	eq("ZIP", "UTF-8 that does not say so, as on a Mac", [take(), files(mods).keys()], ["", ["Höhle/mod.json", "Höhle/assets/日本 é.png"]])
	fresh()
	var old := PackedByteArray([0x48, 0x94, 0x68, 0x6C, 0x65])                    # Höhle
	put(zip, zipped([["", "{}", {"flags": 0, "letters": old + "/mod.json".to_utf8_buffer()}], ["", "a", {"flags": 0, "letters": old + "/assets/".to_utf8_buffer() + PackedByteArray([0x81, 0xE1, 0x82]) + ".png".to_utf8_buffer()}]]))
	eq("ZIP", "the letters of DOS, as Windows writes them", [take(), files(mods).keys()], ["", ["Höhle/mod.json", "Höhle/assets/üßé.png"]])
	fresh()
	put(zip, zipped([["Quest/mod.json", "{}"], ["", "a", {"letters": "Quest/assets/".to_utf8_buffer() + PackedByteArray([0xC3, 0x28, 0xFF]) + ".png".to_utf8_buffer()}]]))
	eq("ZIP", "UTF-8 that is none, although it says so: something that can be written", [take(), files(mods).size()], ["", 2])


## Which letters an old program has used stands nowhere in its zip. What each byte is Windows itself says here.
func letters_of_others() -> void:
	var pages := [850, 437, 852, 1252]
	var out := []
	OS.execute("powershell", ["-NoProfile", "-Command", "$b=[byte[]](128..255); foreach($c in 850,437,852,1252){ [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes([Text.Encoding]::GetEncoding($c).GetString($b))) }"], out, true)
	var windows := {}
	for l: String in out[0].split("\n", false):
		windows[pages[windows.size()]] = Marshalls.base64_to_utf8(l.strip_edges())
	eq("Z1", "(Windows says what the bytes are)", pages.map(func(p: int) -> int: return windows[p].length()), [128, 128, 128, 128])
	var in_page := func(t: String, p: int) -> PackedByteArray:
		var b := PackedByteArray()
		for c in t:
			b.append(c.unicode_at(0) if c.unicode_at(0) < 128 else 128 + windows[p].find(c))
		return b
	var old := func(f: String, content: String, p: int) -> Array: return ["", content, {"flags": 0, "letters": in_page.call(f, p)}]
	var got := func() -> Array:
		var fault := take()
		var there := files(place).keys()
		there.erase("x.zip")
		there.sort()
		return [fault, there]
	var want := func(list: Array) -> Array:
		list.sort()
		return ["", list.map(func(f: String) -> String: return "mods/" + f)]
	var map := '{"tilesets":[{"firstgid":1,"source":"..\\/..\\/Tiled\\/%s.tsx"}]}'

	fresh()
	put(zip, zipped([old.call("Søren/mod.json", "{}", 850), old.call("Søren/assets/Grøn Á.png", "a", 850)]))
	eq("Z1", "a zip from a Danish Windows", got.call(), want.call(["Søren/mod.json", "Søren/assets/Grøn Á.png"]))
	for p: int in pages:                       # one name that a map mentions, and all 128 bytes
		var known: String = {850: "Grøn", 437: "Ωmega", 852: "Żółw", 1252: "Høhle"}[p]
		var list := [["Quest/mod.json", "{}"], ["Quest/" + MAP, map % known if p != 850 else "{}"], old.call("Quest/assets/tilesets/%s.png" % known, "k", p)]
		var names := ["Quest/mod.json", "Quest/" + MAP, "Quest/assets/tilesets/%s.png" % known]
		var none := []
		for i in 128:
			var f := "Quest/assets/%d %s.png" % [i, windows[p][i]]
			list.append(old.call(f, "x", p))
			(names if windows[p].unicode_at(i) >= 160 or p != 1252 or not i + 128 in [0x81, 0x8D, 0x8F, 0x90, 0x9D] else none).append(f)
		fresh()
		put(zip, zipped(list))
		eq("Z1", "code page %d, %s: every byte is what Windows says it is" % [p, "which nothing says" if p == 850 else "in which a map mentions a picture"], got.call(), want.call(names))
		eq("Z1", "... only five bytes that are no letter in Windows stay out", last.left_out.size(), 5 if p == 1252 else 0)
	fresh()
	put(zip, zipped([old.call("Żółw/mod.json", '{"title": "ŻÓŁW", "start": 3}', 852), old.call("Żółw/assets/Skříň.png", "a", 852)]))
	eq("Z1", "the title in mod.json is the name of the folder: that tells it too", [got.call(), last.name], [want.call(["Żółw/mod.json", "Żółw/assets/Skříň.png"]), "Żółw"])
	fresh()
	put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/data/spawns.json", '{"rooms": {"_WestA_Z1": {"tile": "WestA_Łąka", "exits": []}}}'], old.call("Quest/rm_tile_data/WestA/WestA_Łąka.json", "{}", 852)]))
	eq("Z1", "... the table of rooms with the name of a map", got.call(), want.call(["Quest/mod.json", "Quest/data/spawns.json", "Quest/rm_tile_data/WestA/WestA_Łąka.json"]))
	for bad: Array in [["mentions none of them", map % "Höhle"], ["is damaged", '{"tilesets": [{"source": "Żół'], ["mentions both", (map % "¢óêw") + (map % "Żółw")]]:
		fresh()
		put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/" + MAP, bad[1]], old.call("Quest/assets/tilesets/Żółw.png", "k", 852)]))
		eq("Z1", "a map that %s: Western Europe" % bad[0], got.call(), want.call(["Quest/mod.json", "Quest/" + MAP, "Quest/assets/tilesets/¢óêw.png"]))
	# á and ñ have the same number in all three of DOS: the folder is no help then, however many files lie in it
	for h: Array in [[852, "Sárkány", ["erdő", "fű"]], [852, "Král", ["žába", "řeka", "město"]], [437, "niño", ["αδε"]]]:
		var pictures: Array = h[2].map(func(n: String) -> String: return "%s/assets/tilesets/%s.png" % [h[1], n])
		fresh()
		put(zip, zipped([old.call(h[1] + "/mod.json", '{"title": "%s"}' % h[1], h[0]), old.call(h[1] + "/" + MAP, "[%s]" % ",".join(h[2].map(func(n: String) -> String: return map % n)), h[0])]
			+ pictures.map(func(f: String) -> Array: return old.call(f, "p", h[0]))))
		eq("H-08", "the title is the folder, %s, in code page %d: the pictures that a map mentions decide" % [h[1], h[0]], got.call(), want.call([h[1] + "/mod.json", h[1] + "/" + MAP] + pictures))
	fresh()
	var plain := range(150).map(func(i: int) -> String: return "Sárkány/assets/%d.png" % i)
	put(zip, zipped([old.call("Sárkány/mod.json", '{"title": "Sárkány"}', 852)] + plain.map(func(f: String) -> Array: return old.call(f, "p", 852)) + [old.call("Sárkány/" + MAP, map % "erdő", 852), old.call("Sárkány/assets/tilesets/erdő.png", "p", 852)]))
	eq("H-08", "... also behind 150 files with plain names", got.call(), want.call(["Sárkány/mod.json", "Sárkány/" + MAP, "Sárkány/assets/tilesets/erdő.png"] + plain))
	fresh()
	put(zip, zipped([old.call("./Żółw/mod.json", '{"title": "Żółw"}', 852), old.call("./Żółw/assets/a.png", "a", 852)]))
	eq("H-08", "... the title alone still tells it, also with ./ before the folder", got.call(), want.call(["Żółw/mod.json", "Żółw/assets/a.png"]))
	var escaped := func(t: String) -> String: return "".join(Array(t.split("")).map(func(c: String) -> String: return c if c.unicode_at(0) < 128 else "\\u%04x" % c.unicode_at(0)))
	fresh()
	put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/" + MAP, escaped.call(map % "Żółta Łąka 2")], old.call("Quest/assets/tilesets/Żółta Łąka 2.png", "k", 852)]))
	eq("H-06", "a map that has its letters as \\u017b, as Python writes them: %s" % escaped.call("Żółw"), got.call(), want.call(["Quest/mod.json", "Quest/" + MAP, "Quest/assets/tilesets/Żółta Łąka 2.png"]))
	fresh()
	put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/data/spawns.json", escaped.call('{"rooms": {"_WestA_Z1": {"tile": "Łąka", "exits": []}}}')], ["Quest/" + MAP, '{"tilesets":[{"source":"C:\\\\Tiled\\\\Żółw.tsx"}]}'], old.call("Quest/assets/tilesets/Żółw.png", "k", 852), old.call("Quest/rm_tile_data/Łąka.json", "{}", 852)]))
	eq("H-06", "... beside a map with the folders of Windows before the name, which counts as before", got.call(), want.call(["Quest/mod.json", "Quest/data/spawns.json", "Quest/" + MAP, "Quest/assets/tilesets/Żółw.png", "Quest/rm_tile_data/Łąka.json"]))
	fresh()
	var words := "Quest/assets/tilesets/Ż Ω ø é.png"
	put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/" + MAP, (map % "Żółw") + (map % "┼╗ ╬⌐ ├╕ ├⌐")], [words, "a"], ["", "b", {"flags": 0, "letters": words.replace(".png", "2.png").to_utf8_buffer()}]]))
	eq("Z1", "UTF-8 stays UTF-8, whether it says so or not, whatever the maps mention", got.call(), want.call(["Quest/mod.json", "Quest/" + MAP, words, words.replace(".png", "2.png")]))

	fresh()
	put(mods + "/Mine/mod.json", "{}".to_utf8_buffer())
	for p: int in pages:                       # a device of Windows is written with ¹ ² ³ as well
		var devices := ["COM¹.png", "lpt².png", "COM³"].filter(func(f: String) -> bool: return Array(f.split("")).all(func(c: String) -> bool: return c.unicode_at(0) < 128 or c in windows[p]))
		var known: String = {850: "Grøn", 437: "Ωmega", 852: "Żółw", 1252: "Høhle"}[p]
		if not devices.is_empty():
			put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/" + MAP, map % known], old.call("Quest/assets/tilesets/%s.png" % known, "k", p)] + devices.map(func(f: String) -> Array: return old.call("Quest/assets/" + f, "x", p))))
			eq("Z1", "code page %d: names that Windows has for devices stay out" % p, [got.call(), last.left_out], [want.call(["Mine/mod.json", "Quest/mod.json", "Quest/" + MAP, "Quest/assets/tilesets/%s.png" % known]), PackedStringArray(devices.map(func(f: String) -> String: return "assets/" + f))])
			Unpacker._remove(mods + "/Quest")
			refused("Z1: ... nor can the folder have one (%s)" % devices[0].get_basename(), zipped([old.call(devices[0].get_basename() + "/mod.json", '{"title": "%s"}' % devices[0].get_basename(), p)]), Unpacker.BAD_NAME)
		for path: String in ["Quest/é/../../x.png", "Quest\\é\\..\\..\\x.png", "/é.png", "\\\\é\\x.png", "C:/é.png", "C:\\é.png", "..\\é.png"]:
			refused("Z1: a path that leads out, in code page %d: '%s'" % [p, path], zipped([["Quest/mod.json", "{}"], ["Quest/" + MAP, map % known], old.call("Quest/assets/tilesets/%s.png" % known, "k", p), old.call(path, "x", p)]), Unpacker.UNSAFE)
	refused("Z1: ø and Ø are one to Windows", zipped([["Quest/mod.json", "{}"], old.call("Quest/assets/ø.png", "x", 850), old.call("Quest/assets/Ø.png", "x", 850)]), Unpacker.TWICE)

	fresh()
	var many := range(4000).map(func(i: int) -> Array: return old.call("Quest/assets/%04d Żółw.png" % i, "", 852))
	var large := '{"layers":[{"data":[%s]}],' % "123,".repeat(60000).trim_suffix(",") + (map % "Żółw").trim_prefix("{")
	put(zip, zipped([["Quest/mod.json", "{}"], old.call("Quest/assets/tilesets/Żółw.png", "k", 852)] + many + range(120).map(func(i: int) -> Array: return ["Quest/rm_tile_data/WestA/WestA_%d.json" % i, large])))
	var u: Unpacker
	var t := 2500
	for i in 3:
		if t >= 2500:
			u = Unpacker.new()
			var a := Time.get_ticks_msec()
			u.open(zip, mods)
			t = Time.get_ticks_msec() - a
	note("4,001 names of old letters, 120 maps with %d MB: %d ms" % [120 * large.length() >> 20, t])
	eq("Z1", "4,000 such names and 28 MB of maps: still about a second", [t < 2500, u.count, u._files[-121].path.get_file()], [true, 4122, "3999 Żółw.png"])
	u.stop()
	for ill: Array in [["mentions millions of names", '"ø"'.repeat(3500000)], ["is one name of \\u00f8 that never ends", '"' + "\\u00f8".repeat(2500000)], ["... ends in a folder", '"' + "\\u00f8".repeat(2500000) + '/"']]:
		put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/data/spawns.json", ill[1]], old.call("Quest/assets/Żółw.png", "k", 852)]))
		t = 2500
		for i in 3:
			if t >= 2500:
				u = Unpacker.new()
				var a := Time.get_ticks_msec()
				u.open(zip, mods)
				t = Time.get_ticks_msec() - a
				u.stop()
		note("a table that %s: %d ms" % [ill[0], t])
		eq("Z1", "a table that %s, from somebody who means ill: it takes no longer than about a second" % ill[0], [t < 2500, u.fault, u.count], [true, "", 3])


## "Send to > Compressed folder" of Windows, by both of its PowerShells
func by_windows() -> void:
	var from := place + "/made/Quest"
	for f: Array in [["mod.json", "{}"], [MAP, '{"a": 1}'.repeat(300)], ["assets/tilesets/Höhle ß.png", "p"], ["assets/empty.png", ""], ["notes.docx", "n"]]:
		put(from.path_join(f[0]), str(f[1]).to_utf8_buffer())
	var want := files(from)
	want.erase("notes.docx")
	for shell in ["powershell", "pwsh"]:
		Unpacker._remove(mods)
		if FileAccess.file_exists(zip):
			DirAccess.remove_absolute(zip)
		var out := []
		OS.execute(shell, ["-NoProfile", "-Command", "Compress-Archive -LiteralPath '%s' -DestinationPath '%s'" % [from, zip]], out, true)
		eq("ZIP", "zipped by Windows (%s)" % shell, [take(), files(mods + "/Quest") == want, last.left_out], ["", true, PackedStringArray(["notes.docx"])])


# ------------------------------------------------------------------ bad ones
func bad_paths() -> void:
	fresh()
	put(mods + "/Mine/mod.json", "{}".to_utf8_buffer())
	for path in ["../x.png", "Quest/../../x.png", "/x.png", "/Quest/assets/x.png", "C:/x.png", "./C:/x.png", "C:\\x.png", "c:/", "C:x/y.png", "A: notes/x.txt", "Quest/a\\..\\..\\x.png", "\\x.png", "\\\\server\\x.png", "..\\x.png", "Quest/assets/..", "", "__MACOSX/../../x.png"]:
		refused("a path that leads out: '%s'" % path, with([[path, "x"]]), Unpacker.UNSAFE)
	refused("two folders at the top", with([["Other/mod.json", "{}"]]), Unpacker.FOLDERS)
	refused("the files without their folder", zipped([["mod.json", "{}"], [MAP, "x"]]), Unpacker.NO_FOLDER)
	refused("... only mod.json", zipped([["mod.json", "{}"]]), Unpacker.NO_FOLDER)
	for n in ["-x", ".git", "Quest.", "con", "100%", "x".repeat(61), " Quest", "COM7", "lpt9", "Que\nst", "a\u0001b"]:
		refused("a folder that cannot be an adventure: '%s'" % n.left(12), zipped([[n + "/mod.json", "{}"]]), Unpacker.BAD_NAME)
	refused("nothing for the game in it", zipped([["Photos/a.png", "x"], ["Photos/b.txt", "x"]]), Unpacker.NO_ADVENTURE)
	refused("... only a word from somebody", zipped([["Photos/readme.txt", "x"]]), Unpacker.NO_ADVENTURE)
	refused("... nothing in two folders", zipped([["A/a.txt", "x"], ["B/b.txt", "x"]]), Unpacker.NO_ADVENTURE)
	refused("... nothing at all", zipped([]), Unpacker.NO_ADVENTURE)
	var beside := ["A: notes.txt", "1:2 map.txt", "C:zalia_x.png", "C:", "C:.."]
	put(zip, with([["./B: x.txt", "x"]] + beside.map(func(f: String) -> Array: return [f, "x"])))
	eq("Z2", "a file beside the folder with \":\" as its second letter, from a Mac: it stays out and is counted, the adventure comes", [take(), files(mods + "/Quest").keys(), last.left_out],
		["", ["mod.json", MAP], PackedStringArray(["B: x.txt"] + beside)])
	eq("Z2", "... nothing of it is written, neither here nor where that drive stands just now", [files(place).keys(), FileAccess.file_exists("C:zalia_x.png")], [["x.zip", "mods/Mine/mod.json", "mods/Quest/mod.json", "mods/Quest/" + MAP], false])
	Unpacker._remove(mods + "/Quest")
	refused("Z2: ... alone it is no adventure", zipped([["A: notes.txt", "x"]]), Unpacker.NO_ADVENTURE)
	put(zip, with([["how to play 1:2.txt", "x"]] + ["notes 1:2.txt", "assets/x.png:stream", "assets/a:b.png", "assets/C:/x.png"].map(func(f: String) -> Array: return ["Quest/" + f, "x"])))
	eq("G2-06", "a \":\" in a name, as a Mac allows it: that file stays out and is counted, the adventure comes", [take(), files(mods + "/Quest").keys(), last.left_out],
		["", ["mod.json", MAP], PackedStringArray(["notes 1:2.txt", "assets/x.png:stream", "assets/a:b.png", "assets/C:/x.png"])])
	eq("G2-06", "... nothing is beside it, and what was there still is", files(place).keys(), ["x.zip", "mods/Mine/mod.json", "mods/Quest/mod.json", "mods/Quest/" + MAP])
	eq("G2-06", "... the editor does not pack such a file either, and so names it", [Packer.belongs("assets/a:b.png"), Packer.belongs("assets/a b.png")], [false, true])
	Unpacker._remove(mods + "/Quest")
	refused("G2-06: a \":\" in the name of the folder", zipped([["My: Quest/mod.json", "{}"]]), Unpacker.BAD_NAME)
	put(zip, zipped([["Pictures/", ""], ["Quest/", ""], ["Quest/mod.json", "{}"]]))
	eq("BAD", "one good folder, and an empty one beside it: that one does not count", [take(), DirAccess.get_directories_at(mods)], ["", PackedStringArray(["Mine", "Quest"])])
	Unpacker._remove(mods + "/Quest")
	var odd := ["x.gd", "assets/x.gd", "assets/x.tscn", "data/x.json", "assets/con.png", "assets/COM1.x.png", "data/con.json", "rm_tile_data/con.json", "rm_tile_data/nul/a.json", "assets/x.", "assets/x.png ", "assets/x .png/y.png ", "assets/d /y.png",
		"assets/a?.png", "assets/a\nb.png", "assets/.hidden.png", "assets//y.png", "assets/" + "y".repeat(300) + ".png", ".git/config.json"]
	put(zip, with(odd.map(func(f: String) -> Array: return ["Quest/" + f, "x"])))
	eq("BAD", "what the game does not read, and names that not every computer can have, stay out and are counted", [take(), files(mods + "/Quest").keys(), last.left_out], ["", ["mod.json", MAP], PackedStringArray(odd)])
	eq("BAD", "nothing is beside it, and what was there still is", files(place).keys(), ["x.zip", "mods/Mine/mod.json", "mods/Quest/mod.json", "mods/Quest/" + MAP])


## Files at the top with a ":" where they could be taken for the adventure's own: mod.json lies there too, "x.png:stream" is to Windows a
## second content of x.png, "C:mod.json" is mod.json where drive C: stands just now.
func near_to_written() -> void:
	fresh()
	put(mods + "/Mine/mod.json", "{}".to_utf8_buffer())
	OS.execute("powershell", ["-NoProfile", "-Command", "Set-Content -LiteralPath '%s/mods/Mine/mod.json' -Stream s -Value x" % place])
	eq("Z2", "(a second content of a file is seen here)", streams(), ["mod.json:s"])
	fresh()
	put(mods + "/Mine/mod.json", "{}".to_utf8_buffer())
	var top := ["mod.json", '{"title": "top"}']
	var own := [["Quest/mod.json", '{"title": "own"}'], ["Quest/assets/x.png", "p"]]
	var loose := [top, ["x.png", "p"], ["assets/x.png", "p"]]
	var whole := ["mod.json", "assets/x.png"]
	for c: Array in [
			["mod.json at the top and no folder, C:zalia_x.png", loose + [["C:zalia_x.png", "x"]], Unpacker.NO_FOLDER, [], ["C:zalia_x.png"]],
			["mod.json at the top and a whole adventure, C:zalia_x.png", own + [top, ["C:zalia_x.png", "x"]], "", whole, ["C:zalia_x.png"]],
			["mod.json at the top and no folder, x.png:stream", loose + [["x.png:stream", "x"]], Unpacker.NO_FOLDER, [], []],
			["mod.json at the top and a whole adventure, x.png:stream", own + [top, ["x.png", "p"], ["x.png:stream", "x"]], "", whole, []],
			["... x:stream", own + [top, ["x", "p"], ["x:stream", "x"]], "", whole, ["x:stream"]],
			["mod.json at the top and no folder, C:mod.json", loose + [["C:mod.json", "x"]], Unpacker.NO_FOLDER, [], ["C:mod.json"]],
			["a whole adventure, C:mod.json", own + [["C:mod.json", "x"]], "", whole, ["C:mod.json"]],
			["... before it in the list, and in capital letters", [["c:MOD.JSON", "x"]] + own, "", whole, ["c:MOD.JSON"]],
			["... in its folder", own + [["Quest/C:mod.json", "x"]], "", whole, ["C:mod.json"]],
			["an adventure without mod.json, C:mod.json", [["C:mod.json", "{}"], ["Quest/assets/x.png", "p"]], "", ["assets/x.png"], ["C:mod.json"]],
			["nothing but C:mod.json: that is no mod.json without its folder", [["C:mod.json", "{}"]], Unpacker.NO_ADVENTURE, [], ["C:mod.json"]],
			["... nor in a folder", [["Quest/C:mod.json", "{}"]], Unpacker.NO_ADVENTURE, [], ["C:mod.json"]]]:
		put(zip, zipped(c[1]))
		var fault := take()
		var there := files(place).keys()
		there.sort()
		var want: Array = ["mods/Mine/mod.json"] + c[3].map(func(f: String) -> String: return "mods/Quest/" + f) + ["x.zip"]
		want.sort()
		eq("Z2", "%s: what it says, and what is in the folder and beside it" % c[0], [fault, there], [c[2], want])
		eq("Z2", "... it is counted once, or not at all as other files at the top", Array(last.left_out).filter(func(f: String) -> bool: return ":" in f), c[4])
		if fault == "":
			eq("Z2", "... mod.json is the adventure's own, and no other one is told of", [ModFiles.read(mods + "/Quest/mod.json"), last.left_out.size(), last.count], ['{"title": "own"}' if "mod.json" in c[3] else "", c[4].size(), c[3].size()])
		eq("Z2", "... nothing where drive C: stands, no second content", [["C:zalia_x.png", "C:mod.json"].filter(FileAccess.file_exists), streams()], [[], []])
		Unpacker._remove(mods + "/Quest")


## The files below `place` that have a second content, which no list of files shows
func streams() -> Array:
	var out := []
	OS.execute("powershell", ["-NoProfile", "-Command", "Get-ChildItem -LiteralPath '%s' -Recurse -File -Force | Get-Item -Stream * | Where-Object Stream -ne ':$DATA' | ForEach-Object PSChildName" % place], out, true)
	return Array(out[0].replace("\r", "").split("\n", false))


func bad_zips() -> void:
	fresh()
	put(mods + "/Mine/mod.json", "{}".to_utf8_buffer())
	var good := with([])
	var png := ["Quest/assets/a.png", "some words, some words, some words"]
	refused("no zip at all", "Hello, this is no zip. ".repeat(20).to_utf8_buffer(), Unpacker.NO_ZIP)
	refused("an empty file", PackedByteArray(), Unpacker.NO_ZIP)
	refused("four bytes", good.slice(0, 4), Unpacker.NO_ZIP)
	eq("BAD", "a file that is not there", Unpacker.new().open(place + "/none.zip", mods), Unpacker.NO_FILE)
	eq("BAD", "a folder", Unpacker.new().open(mods, mods), Unpacker.NO_FILE)
	for n in [good.size() - 1, good.size() - 22, good.size() / 2, 60]:
		refused("only the first %d bytes of it" % n, good.slice(0, n), Unpacker.DAMAGED)
	refused("the end without the beginning", good.slice(200), Unpacker.DAMAGED)
	var broken := with([png])
	broken[_find(broken, png[0].to_utf8_buffer()) + png[0].length() + 4 + 10] ^= 1
	refused("one byte is another, in the middle of a file", broken, Unpacker.DAMAGED)
	var plain := with([["Quest/assets/a.png", "as it is, as it is", {"packed": false}]])
	plain[_find(plain, "as it is".to_utf8_buffer()) + 3] ^= 1
	refused("... in a file that is not packed", plain, Unpacker.DAMAGED)
	broken = good.duplicate()
	broken[0] = 0
	refused("... at the beginning of a file", broken, Unpacker.DAMAGED)
	refused("the wrong sum", with([png + [{"sum": 5}]]), Unpacker.DAMAGED)
	refused("the list says larger than it is", with([png + [{"size": 60}]]), Unpacker.DAMAGED)
	refused("... smaller", with([png + [{"size": 10}]]), Unpacker.DAMAGED)
	refused("... nothing", with([png + [{"size": 0}]]), Unpacker.DAMAGED)
	refused("... 400 MB in a few bytes", with([png + [{"size": 400 << 20}]]), Unpacker.DAMAGED)
	refused("... longer than the file", with([png + [{"long": 1 << 20}]]), Unpacker.DAMAGED)
	refused("... in a place that is not there", with([png + [{"at": 1 << 20}]]), Unpacker.DAMAGED)
	refused("... in the place of the list", with([png + [{"at": good.size() - 100}]]), Unpacker.DAMAGED)
	refused("... not packed, with two sizes", with([png + [{"packed": false, "size": 5}]]), Unpacker.DAMAGED)
	refused("with a password", with([png + [{"flags": 0x801}]]), Unpacker.LOCKED)
	refused("packed in another way", with([png + [{"method": 14}]]), Unpacker.ODD)
	refused("zip64: a size", with([png + [{"size": 0xFFFFFFFF, "long": 0xFFFFFFFF}]]), Unpacker.ODD)
	refused("zip64: the number of files", with([], {"count": 0xFFFF}), Unpacker.ODD)
	refused("zip64: the place of the list", with([], {"at": 0xFFFFFFFF}), Unpacker.ODD)
	refused("a part of several", with([], {"disk": 1}), Unpacker.ODD)
	refused("more files in the list than there are", with([], {"count": 500}), Unpacker.DAMAGED)
	refused("... one more", with([], {"count": 3}), Unpacker.DAMAGED)
	refused("the list elsewhere", with([], {"at": 7}), Unpacker.DAMAGED)
	refused("the list longer than the file", with([], {"long": 1 << 30}), Unpacker.DAMAGED)
	refused("the same file twice", with([["Quest/mod.json", "{}"]]), Unpacker.TWICE)
	refused("... in capital letters", with([["Quest/MOD.json", "{}"]]), Unpacker.TWICE)
	refused("a file where another one needs a folder", with([["Quest/assets/a.png", "x"], ["Quest/assets/a.png/b.png", "x"]]), Unpacker.NO_ROOM)


func _find(b: PackedByteArray, what: PackedByteArray) -> int:
	for i in b.size():
		if b[i] == what[0] and b.slice(i, i + what.size()) == what:
			return i
	return -1


func too_much() -> void:
	fresh()
	var names := range(Packer.MOST_FILES).map(func(i: int) -> Array: return ["Quest/assets/%d.png" % i, ""])
	refused("too many files", zipped([["Quest/mod.json", "{}"]] + names), Unpacker.TOO_LARGE % [Packer.MOST_FILES + 1, 1, Packer.MOST_FILES, 500])
	var large := []                                # 2 MB of packed zeros are 1 GB: the list says so honestly
	var zeros := PackedByteArray()
	zeros.resize(100 << 20)
	for i in 6:
		large.append(["Quest/assets/%d.png" % i, zeros])
	refused("too large, by the list alone", zipped(large), Unpacker.TOO_LARGE % [6, 600, Packer.MOST_FILES, 500])


# ------------------------------------------------------------------ not to the end, and in the place of another
func half_way() -> void:
	fresh()
	put(mods + "/Mine/mod.json", "{}".to_utf8_buffer())
	var noise := Crypto.new().generate_random_bytes(3 << 20)
	put(zip, with(range(20).map(func(i: int) -> Array: return ["Quest/assets/%d.png" % i, noise])))
	var before := files(place)
	var u := Unpacker.new()
	eq("HALF", "opened: nothing is written yet", [u.open(zip, mods), files(place) == before, u.part()], ["", true, 0.0])
	var more := u.step()
	eq("HALF", "a step: a part of it, and no adventure of its own", [more, u.part() > 0.0 and u.part() < 1.0, files(place).size() > before.size(), DirAccess.dir_exists_absolute(mods + "/Quest")], [true, true, true, false])
	ModInfo.place = place
	eq("HALF", "... no list shows it, neither the game's nor the editor's", ModInfo.all(), PackedStringArray(["Mine"]))
	ModInfo.place = ""
	u.stop()
	eq("HALF", "stopped: nothing is left", [files(place) == before, u.step(), u.finish()], [true, false, Unpacker.DAMAGED])
	u = Unpacker.new()
	u.open(zip, mods)
	u.step()
	eq("HALF", "not to be put in its place before it is whole", [u.finish(), files(place) == before], [Unpacker.DAMAGED, true])
	u = Unpacker.new()
	u.open(zip, mods)
	u.step()
	DirAccess.make_dir_recursive_absolute(mods + "/.unpacking/Quest/assets/19.png")           # as when the disk is full
	while u.step():
		pass
	eq("HALF", "a file cannot be written: said, nothing is left", [u.fault, files(place) == before], [Unpacker.NO_ROOM, true])
	put(mods + "/.unpacking/Old/assets/x.png", "x".to_utf8_buffer())
	FileAccess.set_read_only_attribute(mods + "/.unpacking/Old/assets/x.png", true)
	eq("HALF", "what a last time has left there does not come along", [take(), DirAccess.get_directories_at(mods), DirAccess.dir_exists_absolute(mods + "/.unpacking")], ["", PackedStringArray(["Mine", "Quest"]), false])


func one_that_is_there() -> void:
	fresh()
	put(mods + "/QUEST/mod.json", '{"title": "Mine"}'.to_utf8_buffer())
	put(mods + "/QUEST/work.txt", "of months".to_utf8_buffer())
	var before := files(mods)
	put(zip, with([]))
	var u := Unpacker.new()
	u.open(zip, mods)
	eq("THERE", "one of this name is there, in other letters", u.there(), "QUEST")
	eq("THERE", "without a yes it stays", [take(), files(mods) == before, binned], [Unpacker.THERE % "QUEST", true, []])
	eq("THERE", "yes: the new one, in the old letters, as those of its saves are the same", [take(true), files(mods).keys(), DirAccess.get_directories_at(mods)], ["", ["QUEST/mod.json", "QUEST/" + MAP], PackedStringArray(["QUEST"])])
	eq("THERE", "... the old one is in the recycle bin, whole", binned, [["QUEST (old)", {"mod.json": before["QUEST/mod.json"], "work.txt": before["QUEST/work.txt"]}]])
	put(mods + "/QUEST (old)/mod.json", "{}".to_utf8_buffer())
	bin_works = false
	eq("THERE", "no recycle bin: it stays, and one hears where. Another folder with the name for the old one stays too", [take(true), DirAccess.get_directories_at(mods), last.kept], ["", PackedStringArray(["QUEST", "QUEST (old 2)", "QUEST (old)"]), "QUEST (old 2)"])
	bin_works = true
	put(zip, zipped([["New/mod.json", "{}"]]))
	u = Unpacker.new()
	u.open(zip, mods)
	eq("THERE", "a new name", u.there(), "")


func in_use() -> void:
	fresh()
	put(mods + "/Quest/mod.json", '{"title": "Mine"}'.to_utf8_buffer())
	var before := files(mods)
	put(zip, with([]))
	var h := FileAccess.open(mods + "/Quest/mod.json", FileAccess.READ)
	eq("THERE", "another program has a file of the old one open: said, and everything is as it was", [take(true), files(mods) == before, binned], [Unpacker.IN_USE % "Quest", true, []])
	h.close()
	var u := Unpacker.new()
	u.open(zip, mods)
	while u.step():
		pass
	h = FileAccess.open(mods + "/.unpacking/Quest/mod.json", FileAccess.READ)
	eq("THERE", "... or of the new one: the old one comes back", [u.finish(true), files(mods).get("Quest/mod.json") == before["Quest/mod.json"], binned], [Unpacker.NO_ROOM, true, []])
	h.close()
	Unpacker.clear(mods)
	eq("THERE", "... and is as it was", files(mods) == before, true)


func link(at: String, to: String) -> void:
	OS.execute("cmd", ["/c", "mklink", "/J", at.replace("/", "\\"), to.replace("/", "\\")], [], true)


## Somebody has a link to another folder in his adventure. What is behind it is not deleted.
func links() -> void:
	fresh()
	put(place + "/elsewhere/photos.txt", "p".to_utf8_buffer())
	put(mods + "/Quest/mod.json", "{}".to_utf8_buffer())
	link(mods + "/Quest/link", place + "/elsewhere")
	eq("THERE", "(the link is there)", FileAccess.file_exists(mods + "/Quest/link/photos.txt"), true)
	put(zip, with([]))
	bin_works = false
	eq("THERE", "a link in the old one: what it leads to stays", [take(true), files(place + "/elsewhere").size(), DirAccess.get_directories_at(mods)], ["", 1, PackedStringArray(["Quest", "Quest (old)"])])
	bin_works = true
	for bin in [true, false]:
		fresh()
		put(place + "/work/mod.json", '{"title": "of months"}'.to_utf8_buffer())
		put(place + "/work/assets/mine.png", "m".to_utf8_buffer())
		link(mods + "/Quest", place + "/work")
		put(zip, with([]))
		bin_works = bin
		var before := files(place + "/work")
		eq("THERE", "the adventure itself is a link to where somebody works on it: only the link goes (%s)" % ("the bin works" if bin else "it does not"),
			[take(true), files(place + "/work") == before, DirAccess.get_directories_at(mods), files(mods + "/Quest").size(), binned, last.kept], ["", true, PackedStringArray(["Quest"]), 2, [], ""])
	bin_works = true
	fresh()
	put(place + "/work/a.txt", "a".to_utf8_buffer())
	link(mods + "/.unpacking", place + "/work")
	Unpacker.clear(mods)
	eq("THERE", "... .unpacking is one", [files(place + "/work").size(), DirAccess.dir_exists_absolute(mods + "/.unpacking")], [1, false])


func speed() -> void:
	fresh()
	var small := Crypto.new().generate_random_bytes(400)
	small.append_array("{}, ".repeat(400).to_utf8_buffer())
	put(zip, zipped(range(4999).map(func(i: int) -> Array: return ["Quest/rm_tile_data/WestA/%d.json" % i, small]) + [["Quest/mod.json", "{}"]]))
	measured("5,000 files of 2 KB", 5000)
	fresh()
	var noise := Crypto.new().generate_random_bytes(4 << 20)
	put(zip, zipped(range(25).map(func(i: int) -> Array: return ["Quest/assets/%d.ogg" % i, noise, {"packed": i % 2 == 0}]) + [["Quest/mod.json", "{}"]]))
	measured("100 MB in 25 sounds", 26)
	fresh()
	noise = Crypto.new().generate_random_bytes(50 << 20)
	put(zip, zipped([["Quest/assets/a.wav", noise], ["Quest/assets/b.wav", noise, {"packed": false}], ["Quest/mod.json", "{}"]]))
	measured("100 MB in 2 sounds", 3)


func measured(what: String, n: int) -> void:
	var u := Unpacker.new()
	var t := Time.get_ticks_usec()
	var fault := u.open(zip, mods)
	var opened := Time.get_ticks_usec() - t
	var steps: Array[int] = []
	var more := true
	while more:
		var a := Time.get_ticks_usec()
		more = u.step()
		steps.append(Time.get_ticks_usec() - a)
	var a := Time.get_ticks_usec()
	if fault == "":
		fault = u.finish()
	var last_step := Time.get_ticks_usec() - a
	var all := Time.get_ticks_usec() - t
	eq("SPEED", what, [fault, files(mods).size()], ["", n])
	note("%s: the list %d ms, %d steps, the longest %d ms, in its place %d ms, together %d ms" % [what, opened / 1000, steps.size(), steps.max() / 1000, last_step / 1000, all / 1000])
	u = Unpacker.new()
	u.open(zip, mods)
	while u.part() < 0.6 and u.step():
		pass
	a = Time.get_ticks_usec()
	u.stop()
	note("... stopped after more than half of it: %d ms" % ((Time.get_ticks_usec() - a) / 1000))


## The old one is not deleted by us, whatever the bin says.
func bin_that_refuses() -> void:
	fresh()
	put(mods + "/Quest/mod.json", '{"title": "Mine"}'.to_utf8_buffer())
	var before := files(mods + "/Quest")
	put(zip, with([]))
	eq("BIN", "it works: nothing is left in mods, nothing to say", [take(true), last.kept, binned.size()], ["", "", 1])
	Unpacker._remove(mods + "/Quest")
	put(mods + "/Quest/mod.json", '{"title": "Mine"}'.to_utf8_buffer())
	bin_works = false
	eq("BIN", "it refuses: the old one is whole, under its other name", [take(true), last.kept, files(mods + "/Quest (old)") == before, files(mods + "/Quest").size()], ["", "Quest (old)", true, 2])
	bin_works = true
	Unpacker.has_bin = func(_folder: String) -> bool: return false
	eq("BIN", "no bin: it is not even asked", Unpacker._to_bin(place + "/nothing"), ERR_UNAVAILABLE)
	Unpacker.has_bin = Unpacker._has_bin
	eq("BIN", "on another computer there is no bin, and Windows would delete it: not even tried", Unpacker._to_bin("//nobody/mods/Quest (old)"), ERR_UNAVAILABLE)


## The new one cannot take the place, and the old one cannot come back: another program has both open, the old one just then.
func two_go_wrong() -> void:
	fresh()
	put(mods + "/Quest/mod.json", '{"title": "Mine"}'.to_utf8_buffer())
	var before := files(mods + "/Quest")
	put(zip, with([]))
	var u := Unpacker.new()
	u.open(zip, mods)
	while u.step():
		pass
	var h := FileAccess.open(mods + "/.unpacking/Quest/mod.json", FileAccess.READ)
	var t := open_later(mods + "/Quest (old)/mod.json")
	var fault := u.finish(true)
	var h2: FileAccess = t.wait_to_finish()
	eq("TWO", "said, with the name that the old one has now", [h2 != null, fault, u.kept, binned], [true, Unpacker.ASTRAY % "Quest (old)", "Quest (old)", []])
	h.close()
	if h2 != null:
		h2.close()
	eq("TWO", "... where it is whole", files(mods + "/Quest (old)") == before, true)


## Opens a file as soon as it is there
func open_later(file: String) -> Thread:
	var t := Thread.new()
	t.start(func() -> FileAccess:
		for i in 4000:
			if FileAccess.file_exists(file):
				return FileAccess.open(file, FileAccess.READ)
			OS.delay_usec(300)
		return null)
	return t


## Another copy of the game clears mods/.unpacking, or something that looks for viruses takes a file away.
func gone_meanwhile() -> void:
	for how in ["gone", "shorter", "empty one gone"]:
		fresh()
		put(mods + "/Quest/mod.json", '{"title": "Mine"}'.to_utf8_buffer())
		put(zip, with([["Quest/assets/a.png", "abc"], ["Quest/assets/b.png", ""]]))
		var before := files(place)
		var u := Unpacker.new()
		u.open(zip, mods)
		while u.step():
			pass
		var at := mods + "/.unpacking/Quest/assets/%s.png" % ("b" if how == "empty one gone" else "a")
		DirAccess.remove_absolute(at)
		if how == "shorter":
			put(at, "ab".to_utf8_buffer())
		eq("AWAY", "a file of the new one is %s before it is put in place: the old one stays" % how, [u.finish(true), files(place) == before, binned, u.kept], [Unpacker.GONE, true, [], ""])
	fresh()
	var noise := Crypto.new().generate_random_bytes(3 << 20)
	put(mods + "/Quest/mod.json", '{"title": "Mine"}'.to_utf8_buffer())
	put(zip, with(range(20).map(func(i: int) -> Array: return ["Quest/assets/%d.png" % i, noise]) + [["Quest/custom_dungeon_graphics/a.png", "a"]]))
	var before := files(place)
	var u := Unpacker.new()
	u.open(zip, mods)
	u.step()
	Unpacker.clear(mods)
	while u.step():
		pass
	eq("AWAY", "all of it goes in the middle of the work: the next file finds no folder", [u.fault, files(place) == before], [Unpacker.GONE, true])


func in_the_way() -> void:
	fresh()
	put(mods + "/quest", "somebody's file".to_utf8_buffer())
	put(zip, with([]))
	var before := files(place)
	eq("WAY", "a file has the name of the folder: it stays", [take(), files(place) == before], [Unpacker.FILE_THERE % "Quest", true])
	DirAccess.remove_absolute(mods + "/quest")
	var u := Unpacker.new()
	u.open(zip, mods)
	while u.step():
		pass
	put(mods + "/Quest", "somebody's file".to_utf8_buffer())
	eq("WAY", "... also if it comes at the last moment", [u.finish(), FileAccess.get_file_as_string(mods + "/Quest")], [Unpacker.FILE_THERE % "Quest", "somebody's file"])
	fresh()
	put(mods + "/Quest/mod.json", "{}".to_utf8_buffer())
	var outside := zip
	zip = mods + "/Quest/sub/New.zip"
	put(zip, with([]))
	before = files(mods)
	eq("WAY", "the zip lies in the folder that it replaces: said at once", [Unpacker.new().open(zip, mods), Unpacker.new().open(zip.replace("/", "\\").to_upper(), mods), files(mods) == before], [Unpacker.LIES_INSIDE, Unpacker.LIES_INSIDE, true])
	zip = mods + "/Quest.zip"
	put(zip, with([]))
	eq("WAY", "... beside it: nothing wrong with that", take(true), "")
	zip = outside
	fresh()
	put(mods + "/.unpacking/Quest/mod.json", "old".to_utf8_buffer())
	var h := FileAccess.open(mods + "/.unpacking/Quest/mod.json", FileAccess.READ)
	put(zip, with([]))
	eq("WAY", "what a last time has left there is in use", take(), Unpacker.NOT_EMPTY)
	h.close()


## Unpacked by Windows into a folder of its own and zipped again, or with the folder mods
func too_deep() -> void:
	fresh()
	refused("one folder too many", zipped([["quest/quest/mod.json", "{}"], ["quest/quest/data/spawns.json", "{}"]]), Unpacker.TOO_DEEP)
	refused("... two, from GitHub", zipped([["repo-main/README.md", "x"], ["repo-main/mods/quest/mod.json", "{}"]]), Unpacker.TOO_DEEP)
	refused("... without mod.json", zipped([["a/b/notes.txt", "x"], ["a/b/data/more/data/spawns.json", "{}"]]), Unpacker.TOO_DEEP)
	refused("... with only its map", zipped([["a/b/rm_tile_data/WestA/WestA_1.json", "{}"]]), Unpacker.TOO_DEEP)
	refused("a program with pictures of its own is no adventure that lies too deep", zipped([["repo-main/README.md", "x"], ["repo-main/src/assets/logo.png", "x"], ["repo-main/src/data/x.json", "x"]]), Unpacker.NO_ADVENTURE)
	refused("... no adventure further down either", zipped([["a/b/data/x.csv", "x"], ["a/b/assets.txt", "x"], ["a/b/mod.json.bak", "x"]]), Unpacker.NO_ADVENTURE)
	refused("the folders of an adventure at the top, without mod.json", zipped([["data/spawns.json", "{}"], ["assets/a.png", "x"]]), Unpacker.NO_FOLDER)


## Where the game looks for the file `path` of res:// in an adventure, letter for letter
func asked(path: String) -> String:
	for d: Array in ModFiles.DIRS:
		if path.begins_with(d[0]):
			return d[1] + path.trim_prefix(d[0])
	return ""


## On Windows `Data/Enemies.json` is found as well, on a phone it is not. So what is unpacked has the names that the game asks for.
func capitals() -> void:
	var want := [ModInfo.FILE, asked("res://data/enemies.json"), asked("res://data/ow_exit_table.json"), asked("res://data/ow_tile_data/OvrwA_00.json"), asked(OWMapFile.DIR + "OverworldData01.txt"),
		asked(SceneLoader.scene_json_path("WestA_001")), asked(SceneLoader.scene_json_path("PalcA_013"))]
	for how: Callable in [func(f: String) -> String: return f.to_upper(), func(f: String) -> String: return f.to_lower(), func(f: String) -> String: return f.capitalize().replace(" ", "_") if not "/" in f else f[0].to_upper() + f.substr(1)]:
		fresh()
		var them := want.map(how)
		put(zip, zipped(them.map(func(f: String) -> Array: return ["Quest/" + f, "{}"])))
		var there := [take(), last.left_out]
		var got := files(mods + "/Quest").keys()
		eq("G2-07", "%s, %s ...: they come out as the game asks for them" % [them[0], them[1]], [there, want.filter(func(f: String) -> bool: return not f in got), got.size()], [["", PackedStringArray()], [], want.size()])
	fresh()
	put(zip, zipped(["Assets/Tilesets/Own.PNG", "Custom_PlayerCharacter_Graphics/Zoe_Me.JPG", "CUSTOM_dungeon_graphics/Moss_Me.png", "ReadMe.txt", "Mod.json"].map(func(f: String) -> Array: return ["My Quest/" + f, "{}"])))
	take()
	var got := files(mods + "/My Quest").keys()
	got.sort()
	eq("G2-07", "pictures and words keep the names that their maker has given them, only the folder is that of the game", got,
		["ReadMe.txt", "assets/Tilesets/Own.PNG", "%s/Moss_Me.png" % TileDB.CUSTOM_DUNGEON_DIR, "%s/Zoe_Me.JPG" % PCSkins.CUSTOM_DIR_NAME, "mod.json"])
	fresh()
	refused("G2-07: two files that would be one then, from a computer that tells them apart", with([["Quest/data/enemies.json", "{}"], ["Quest/Data/Enemies.json", "{}"]]), Unpacker.TWICE)
	put(mods + "/Mine/Data/Enemies.json", "{}".to_utf8_buffer())
	put(zip, with([]))
	take()
	eq("G2-07", "an adventure that is there already is not touched", files(mods + "/Mine").keys(), ["Data/Enemies.json"])
	var from := place + "/made/Quest"
	for f: String in ["Mod.json", "Data/Enemies.json", "Assets/enemies/a.png", "RM_tile_data/westa/WESTA_001.json"]:
		put(from.path_join(f), '{"a": 1}'.to_utf8_buffer())
	var fault := Packer.pack("Quest", from, zip)
	eq("G2-07", "the same through the editor's own zip", [fault, take(true), files(mods + "/Quest").keys().filter(func(f: String) -> bool: return not f in ["mod.json", "data/enemies.json", "assets/enemies/a.png", asked(SceneLoader.scene_json_path("WestA_001"))])], ["", "", []])


## Maps can have names that only the adventure knows. The game asks for them as its table of rooms has them, and for their folder by
## the first letters of the name.
func names_of_its_own() -> void:
	var rooms := func(tiles: Array) -> String:
		var out := {}
		for i in tiles.size():
			out["_WestA_Z%d" % i] = {"tile": tiles[i], "exits": []}
		return JSON.stringify({"rooms": out, "tiles": {}})
	var maps := func(table: Variant, names: Array) -> Array:
		fresh()
		put(zip, zipped([["Quest/mod.json", "{}"]] + names.map(func(f: String) -> Array: return ["Quest/" + f, "{}"]) + ([["Quest/Data/Spawns.json", table]] if table != null else [])))
		var fault := take()
		return [fault] + files(mods + "/Quest").keys().filter(func(f: String) -> bool: return f.to_lower().begins_with("rm_tile_data"))
	var ask := func(tile: String) -> String: return asked(SceneLoader.scene_json_path(tile))
	eq("G2-07", "a map that the game does not know, no table names it: its name stays, its folder goes by it", maps.call(null, ["Rm_tile_data/MYCAV/MyCave_1.JSON"]), ["", ask.call("MyCave_1")])
	eq("G2-07", "... its table names it as the file is called: so it stays", maps.call(rooms.call(["myCave_1"]), ["rm_tile_data/myCav/myCave_1.json"]), ["", ask.call("myCave_1")])
	eq("G2-07", "... its table has other capital letters, which Windows does not mind: those of the table count", maps.call(rooms.call(["WestA_Cave"]), ["rm_tile_data/westa/westa_cave.json"]), ["", ask.call("WestA_Cave")])
	eq("G2-07", "... a room of its own with a map that the game has too, written otherwise: the table counts, or the room has no map", maps.call(rooms.call(["westa_001"]), ["rm_tile_data/WestA/WestA_001.json"]), ["", ask.call("westa_001")])
	eq("G2-07", "... a map in a folder in which the game never looks stays there", maps.call(rooms.call(["WestA_Cave"]), ["rm_tile_data/old/Cave.json"]), ["", "rm_tile_data/old/Cave.json"])
	eq("G2-07", "... a table with a letter and a sign apart, as a Mac writes it", maps.call(rooms.call(["WestA_Ho\u0308hle"]), ["rm_tile_data/westa/westa_ho\u0308hle.json"]), ["", ask.call("WestA_Höhle")])
	for bad: Variant in ["{ damaged", "[1, 2]", '{"rooms": [1]}', '{"rooms": {"_WestA_1": 5, "_WestA_2": {"tile": 7}, "_WestA_3": {}}}', ""]:
		eq("G2-07", "... a table that is none (%s): the names of the game count" % bad.left(12), maps.call(bad, ["rm_tile_data/westa/westa_001.json"]), ["", ask.call("WestA_001")])
	fresh()
	put(zip, zipped([["Quest/mod.json", "{}"], ["Quest/data/spawns.json", rooms.call(["WestA_001"]), {"sum": 5}]]))
	eq("G2-07", "... a table that is damaged in the zip: said", [take(), files(mods)], [Unpacker.DAMAGED, {}])


func long_names() -> void:
	fresh()
	put(mods + "/Mine/mod.json", "{}".to_utf8_buffer())
	refused("a name of 845 bytes: nobody has that", with([["Quest/notes/" + "x".repeat(833), "x"]]), Unpacker.TOO_LONG)
	refused("... 6,000 folders in each other", with([["Quest/assets/" + "a/".repeat(6000) + "x.png", "x"]]), Unpacker.TOO_LONG)
	refused("... at the top", with([["x".repeat(845), "x"]]), Unpacker.TOO_LONG)
	var good := ["assets/" + "a/".repeat(8) + "x.png", "assets/" + "y".repeat(139) + ".png"]                    # ten parts, 150 letters
	var odd := ["assets/" + "a/".repeat(9) + "x.png", "assets/" + "y".repeat(140) + ".png", "assets/" + "a/".repeat(180) + "x.png", "notes/" + "x".repeat(832)]
	put(zip, with((good + odd).map(func(f: String) -> Array: return ["Quest/" + f, "x"])))
	eq("LONG", "more than 10 parts or 150 letters inside of the adventure stay out and are counted", [take(), files(mods + "/Quest").has(good[0]), files(mods + "/Quest").has(good[1]), last.count, last.left_out], ["", true, true, 4, PackedStringArray(odd)])
	eq("LONG", "... Packer leaves them out as well, and says so", [Packer.belongs(good[0]), Packer.belongs(good[1]), odd.any(Packer.belongs)], [true, true, false])


## The longest lists that there can be, with an entry for the zip's first file and 65,000 more that lie at the same place
func long_lists() -> void:
	fresh()
	var longest := 4 * (60 + 1 + Packer.MOST_LETTERS)
	for what: Array in [["short names", 65000, "", 0, ".html", 65000], ["as long as they can be", 37000, "x", longest, ".html", 37000], ["as long as the list lets them", 65000, "x", 460, ".html", 65000], ["... in old letters", 37000, "", longest, ".png", -1], ["... in folders", 37000, "/a", longest, ".png", 37000],
			["... that belong, with a sign that Windows does not have", 65000, "", 0, "?.png", 65000], ["whose list alone has 55 MB", 65000, "x", longest, ".html", -1], ["that Packer can pack, with four bytes for each letter", 4999, "😀", 558, ".png", 0]]:
		put(zip, list_of(what[1], what[2], what[3], what[4]))
		var u: Unpacker
		var fault := ""
		var t := 2500
		for i in 3:                                # other programs can be busy at this moment
			if t >= 2500:
				u = Unpacker.new()
				var a := Time.get_ticks_msec()
				fault = u.open(zip, mods)
				t = Time.get_ticks_msec() - a
		note("%d %s: %d ms, '%s', %d files, %d left out" % [what[1], what[0], t, fault, u.count, u.left_out.size()])
		eq("LONG", "%d %s: the list takes no longer than about a second" % [what[1], what[0]], t < 2500, true)
		eq("LONG", "... taken or refused", [fault, u.left_out.size()] if what[5] >= 0 else fault, ["", what[5]] if what[5] >= 0 else Unpacker.TOO_LONG)


## `n` names of `long` bytes with `fill` in the middle, "" = a letter of DOS; 0 = nothing in the middle
func list_of(n: int, fill: String, long: int, behind: String) -> PackedByteArray:
	var good := zipped([["Quest/mod.json", "{}"]])
	var at := good.decode_u32(good.size() - 6)
	var first := good.slice(at, good.size() - 22)
	var room := maxi(0, long - "Quest/assets/00000".length() - behind.length())
	var middle := (fill if fill != "" else "x").repeat(room).to_utf8_buffer().slice(0, room - room % maxi(1, fill.to_utf8_buffer().size()))
	if fill == "":
		middle.fill(0x81)
	var list := first
	for i in n:
		var name := ("Quest/assets/%05d" % i).to_utf8_buffer() + middle + behind.to_utf8_buffer()
		var e := first.slice(0, 46)
		e.encode_u16(28, name.size())
		list.append_array(e + name)
	var end := good.slice(good.size() - 22)
	end.encode_u16(8, n + 1)
	end.encode_u16(10, n + 1)
	end.encode_u32(12, list.size())
	return good.slice(0, at) + list + end


## The Finder writes an ö as an o and a sign of its own, and the game would not find what is called so.
func signs() -> void:
	fresh()
	put(zip, zipped([["Ho\u0308hle/mod.json", "{}"], ["Ho\u0308hle/assets/A\u030Angstro\u0308m e\u0301.png", "x"], ["Ho\u0308hle/assets/c\u030C S\u0326 I\u0307 n\u0303.png", "x"], ["Ho\u0308hle/assets/x\u0308.png", "x"]]))
	eq("SIGNS", "letter and sign become one, where there is one", [take(), last.name, files(mods).keys()], ["", "Höhle", ["Höhle/mod.json", "Höhle/assets/x\u0308.png", "Höhle/assets/Ångström é.png", "Höhle/assets/č Ș İ ñ.png"]])
	var all := ""
	var apart := ""
	for k: String in AdventureSelect.LIKE:
		for c: String in AdventureSelect.LIKE[k]:
			if not c in "ÆÐŁØŒßẞ’‘`´\"“”„–—":
				all += c
	for sign: String in ModFiles.SIGNS:
		var pairs: String = ModFiles.SIGNS[sign]
		for i in range(0, pairs.length(), 2):
			apart += pairs[i + 1]
	var a := Array(all.split(""))
	var b := Array(apart.split(""))
	a.sort()
	b.sort()
	eq("SIGNS", "every letter that the page knows how to show", b, a)


func one_large_file() -> void:
	fresh()
	var zeros := PackedByteArray()
	zeros.resize(Packer.MOST_FILE + 1)
	refused("one file that is too large to hold it in memory on a phone", with([["Quest/assets/Long song.ogg", zeros]]), Unpacker.LARGE_FILE % ["Long song.ogg", 101, 100])
	zeros.resize(Packer.MOST_FILE)
	put(zip, with([["Quest/assets/a.ogg", zeros]]))
	eq("BIG", "... just as large as one can be", [take(), FileAccess.get_size(mods + "/Quest/assets/a.ogg")], ["", Packer.MOST_FILE])
	fresh()
	zeros.resize(5000)
	var end := "x".to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP).slice(-8)                     # as the engine wants it: it looks no further
	refused("one byte that is 5,000 when it is packed: 60 files like that could each read the whole zip", with([["Quest/assets/a.png", "x", {"behind": end + zeros}]]), Unpacker.DAMAGED)


## A picture is written one way in the map and the other way on the disk: its maker has it from a Mac, the player from our zip.
func signs_apart() -> void:
	var apart := "Ho\u0308hle"
	var map := '{"width": 1, "height": 1, "layers": [], "tilesets": [{"firstgid": 1, "source": "%s.tsx"}]}'
	var picture := Image.create(128, 128, false, Image.FORMAT_RGBA8).save_png_to_buffer()
	for how: Array in [["as it is at its maker's, both apart", apart, apart, false], ["packed and unpacked", apart, apart, true], ["the map apart", apart, "Höhle", false], ["the picture apart", "Höhle", apart, false], ["neither", "Höhle", "Höhle", false]]:
		fresh()
		ModInfo.place = place
		put(mods + "/Quest/mod.json", "{}".to_utf8_buffer())
		put(mods + "/Quest/" + MAP, (map % how[1]).to_utf8_buffer())
		put(mods + "/Quest/rm_tile_data/WestA/%s.json" % how[2], (map % "x").to_utf8_buffer())
		put(mods + "/Quest/assets/tilesets/%s.png" % how[2], picture)
		if how[3]:
			eq("SIGNS", "(packed and unpacked)", [Packer.pack("Quest", mods + "/Quest", zip), take(true)], ["", ""])
		ModFiles.boot(PackedStringArray(["--mod", "Quest"]))
		var name: String = JSON.parse_string(ModFiles.text("res://data/" + MAP)).tilesets[0].source.get_file().get_basename()
		TileDB.scene_set = null
		TileDB._scene_ids.clear()
		TileDB._ow_ids.clear()
		TileDB.build()
		eq("SIGNS", "%s: the game finds the picture that the map names" % how[0], [TileDB.resolve(name, false)[0] >= 0, ModFiles.asset("res://assets/tilesets/%s.png" % how[1]) != "", ResourceLoader.exists("res://assets/tilesets/%s.png" % how[1])], [true, true, true])
		if how[1] == how[2]:
			eq("SIGNS", "... and a map of that name", ModFiles.outside("res://data/rm_tile_data/WestA/%s.json" % how[1]) != "", true)
		var file := ModFiles.asset("res://assets/tilesets/%s.png" % how[1])
		ModFiles.drop_asset("res://assets/tilesets/%s.png" % how[1])
		eq("SIGNS", "... damaged: it is out", [file != "", ModFiles.asset("res://assets/tilesets/%s.png" % how[2])], [true, ""])
	ModFiles.boot(PackedStringArray([]))
	ModInfo.place = ""
	TileDB.scene_set = null
	TileDB._scene_ids.clear()
	TileDB._ow_ids.clear()


## What cannot be made smaller becomes larger, and with some programs by more than with others.
func a_little_larger() -> void:
	fresh()
	var noise := Crypto.new().generate_random_bytes(3 << 20)
	var body := PackedByteArray()
	for i in range(0, noise.size(), 125):      # pieces of 125 bytes with five before each: 4 in 100 more
		var long := mini(125, noise.size() - i)
		body.append_array([1 if i + long == noise.size() else 0, long, 0, 255 - long, 255])
		body.append_array(noise.slice(i, i + long))
	put(zip, with([["Quest/assets/a.ogg", noise, {"body": body}]]))
	eq("BIG", "3 MB that are 4 in 100 larger when they are packed", [body.size() * 100 / noise.size(), take(), FileAccess.get_file_as_bytes(mods + "/Quest/assets/a.ogg") == noise], [104, "", true])


## The tar of Windows, which is that of a Mac too
func by_tar() -> void:
	var tar := OS.get_environment("SystemRoot").path_join("System32/tar.exe")
	if not FileAccess.file_exists(tar):
		note("there is no tar here")
		return
	fresh()
	var from := place + "/made"
	put(from + "/Quest/mod.json", "{}".to_utf8_buffer())
	put(from + "/Quest/assets/a.ogg", Crypto.new().generate_random_bytes(3 << 20))
	put(from + "/Quest/assets/b.png", "b".to_utf8_buffer())
	var want := files(from)
	for what in ["Quest", "."]:
		Unpacker._remove(mods)
		if FileAccess.file_exists(zip):
			DirAccess.remove_absolute(zip)
		var rc := OS.execute(tar, ["-a", "-cf", zip, "-C", from, what])
		eq("ZIP", "zipped by the tar of Windows (%s), with a sound" % what, [rc, take(), files(mods) == want, last.left_out], [0, "", true, PackedStringArray()])


func all_that_packer_packs() -> void:
	for how: Array in [["Japanese letters, 60 and 89", "冒".repeat(60), "assets/" + "日".repeat(78) + ".png"], ["four bytes for each letter, 60 and 150", "😀".repeat(60), "assets/" + "😀".repeat(69) + "/" + "😀".repeat(69) + ".png"]]:
		fresh()
		var from: String = place + "/made/" + how[1]
		put(from + "/mod.json", "{}".to_utf8_buffer())
		put(from.path_join(how[2]), "x".to_utf8_buffer())
		eq("ZIP", "there and back: %s" % how[0], [how[2].length(), Packer.pack(how[1], from, zip), take(), files(mods.path_join(how[1])) == files(from)], [how[2].length(), "", "", true])
