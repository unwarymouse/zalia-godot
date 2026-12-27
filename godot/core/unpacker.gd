class_name Unpacker
## An adventure out of a zip into the folder mods. What such a zip looks like stands at the head of editor/packer.gd; those that
## people make by hand in Windows or on a Mac, and those of GitHub, are taken as well. Nothing is drawn here
## (ui/adventure_select.gd):
##
##   var u := Unpacker.new()
##   u.open(zip, mods)         reads its list. "" = `name`, `count` and `left_out` are known, else what is wrong with it
##   while u.step(): ...       unpacks a little at a time; `fault` says if something went wrong
##   u.finish(true)            puts it in its place in mods. true = also where one of that name is
##   u.stop()                  away with it; also right after a fault
##
## The zip comes from somebody that nobody knows. So its whole list is looked at before anything is written, no number in it is
## believed before it was compared with the length of the file, and everything goes into mods/.unpacking first. Until finish()
## nothing else in mods is touched.
## Not with ZIPReader: it looks for each file from the first one on, and makes room for whatever size the zip claims.

const WORK := ".unpacking"                     # in mods; ModInfo.all does not show it
const BUDGET := 25                             # milliseconds for a step. One file goes in one piece, up to Packer.MOST_FILE
const BIT := 65536

# what is wrong with a zip, for the player
const NO_FILE := "THIS FILE CANNOT BE READ."
const NO_ZIP := "THIS IS NOT A ZIP FILE."
const DAMAGED := "THIS ZIP IS DAMAGED, OR A PART OF IT IS MISSING. GET IT ONCE MORE."
const NO_ADVENTURE := "THIS IS NOT AN ADVENTURE FOR ZALIA."
const UNSAFE := "THIS ZIP WANTS TO WRITE OUTSIDE OF ITS FOLDER. NOTHING OF IT IS USED."
const LOCKED := "THIS ZIP HAS A PASSWORD. THE GAME CANNOT OPEN IT."
const ODD := "THIS ZIP IS PACKED IN A WAY THAT THE GAME CANNOT READ. UNPACK IT YOURSELF INTO THE FOLDER MODS."
const TWICE := "THIS ZIP HAS A FILE IN IT TWICE. NOTHING OF IT IS USED."
const FOLDERS := "THERE IS MORE THAN ONE FOLDER IN THIS ZIP. UNPACK IT YOURSELF INTO THE FOLDER MODS."
const NO_FOLDER := "THE FILES IN THIS ZIP ARE IN NO FOLDER. UNPACK THEM YOURSELF INTO A NEW FOLDER IN MODS."
const BAD_NAME := "THE FOLDER IN THIS ZIP HAS A NAME THAT DOES NOT WORK. UNPACK IT YOURSELF INTO MODS AND GIVE IT ANOTHER ONE."
const TOO_DEEP := "THE ADVENTURE LIES TOO DEEP IN THIS ZIP. UNPACK IT YOURSELF AND PUT THE FOLDER WITH MOD.JSON INTO THE FOLDER MODS."
const TOO_LONG := "THIS ZIP HAS NAMES IN IT THAT ARE TOO LONG. NOTHING OF IT IS USED."
const TOO_LARGE := "TOO LARGE: %d FILES WITH %d MB. AN ADVENTURE CAN HAVE %d FILES WITH %d MB."
const LARGE_FILE := "'%s' IN THIS ZIP IS TOO LARGE: %d MB. ONE FILE OF AN ADVENTURE CAN HAVE %d MB."
const NO_ROOM := "IT CANNOT BE WRITTEN INTO THE FOLDER MODS. IS THE DISK FULL? MAY THE GAME WRITE THERE?"
const NOT_EMPTY := "THE FOLDER MODS/.UNPACKING CANNOT BE EMPTIED. DOES ANOTHER PROGRAM HAVE IT OPEN?"
const GONE := "SOME OF THE NEW FILES ARE GONE AGAIN. IS THE GAME OPEN TWICE? TRY IT ONCE MORE."
const NO_COPY := "THERE IS NO ROOM FOR THIS ZIP. IS THE DISK FULL?"
const THERE := "'%s' IS THERE ALREADY."
const FILE_THERE := "THERE IS A FILE CALLED '%s' IN THE FOLDER MODS. TAKE IT AWAY FIRST."
const LIES_INSIDE := "THIS ZIP LIES IN THE FOLDER THAT IT REPLACES. PUT IT SOMEWHERE ELSE FIRST."
const ASTRAY := "THE NEW ONE CANNOT BE PUT IN PLACE. YOUR OLD ONE IS NOW IN MODS/%s. GIVE IT ITS NAME BACK."
const IN_USE := "'%s' CANNOT BE REPLACED. DOES ANOTHER PROGRAM HAVE IT OPEN?"

# the parts of a zip, by the first four bytes of each, and how long they are at least
const END := 0x06054b50
const END_SIZE := 22
const ENTRY := 0x02014b50
const ENTRY_SIZE := 46
const LOCAL := 0x04034b50
const LOCAL_SIZE := 30
const MOST_LIST := 32 * 1024 * 1024            # bytes of the list: about a second ...
const MOST_NAME := 4 * (60 + 1 + Packer.MOST_LETTERS)            # ... of a name in it: all that Packer packs, whatever the letters ...
const MOST_FOREIGN := Packer.MOST_FILES * MOST_NAME              # ... and of all names that are looked at letter by letter
const NOT_IN_32 := 0xFFFFFFFF                  # "look in the zip64 part"
const MOST_TABLE := 16 * 1024 * 1024           # of the table of rooms, to look into it before its turn. The game's own has 1.2 MB

## Names that are not in UTF-8 do not say which letters they have. The upper half of those that there can be: of DOS in Western Europe
## (code page 850), in America (437), from Poland to Romania (852), and of Windows in Western Europe (1252). The first ones count if
## nothing tells them apart (_which_letters): they have all the letters of the second, and more of them where that has signs.
const LETTERS := ["ÇüéâäàåçêëèïîìÄÅÉæÆôöòûùÿÖÜø£Ø×ƒáíóúñÑªº¿®¬½¼¡«»░▒▓│┤ÁÂÀ©╣║╗╝¢¥┐└┴┬├─┼ãÃ╚╔╩╦╠═╬¤ðÐÊËÈıÍÎÏ┘┌█▄¦Ì▀ÓßÔÒõÕµþÞÚÛÙýÝ¯´\u00AD±‗¾¶§÷¸°¨·¹³²■\u00A0",
	"ÇüéâäàåçêëèïîìÄÅÉæÆôöòûùÿÖÜ¢£¥₧ƒáíóúñÑªº¿⌐¬½¼¡«»░▒▓│┤╡╢╖╕╣║╗╝╜╛┐└┴┬├─┼╞╟╚╔╩╦╠═╬╧╨╤╥╙╘╒╓╫╪┘┌█▄▌▐▀αßΓπΣσµτΦΘΩδ∞φε∩≡±≥≤⌠⌡÷≈°∙·√ⁿ²■\u00A0",
	"ÇüéâäůćçłëŐőîŹÄĆÉĹĺôöĽľŚśÖÜŤťŁ×čáíóúĄąŽžĘę¬źČş«»░▒▓│┤ÁÂĚŞ╣║╗╝Żż┐└┴┬├─┼Ăă╚╔╩╦╠═╬¤đĐĎËďŇÍÎě┘┌█▄ŢŮ▀ÓßÔŃńňŠšŔÚŕŰýÝţ´\u00AD˝˛ˇ˘§÷¸°¨˙űŘř■\u00A0",
	"€?‚ƒ„…†‡ˆ‰Š‹Œ?Ž??‘’“”•–—˜™š›œ?žŸ\u00A0¡¢£¤¥¦§¨©ª«¬\u00AD®¯°±²³´µ¶·¸¹º»¼½¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖ×ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõö÷øùúûüýþÿ"]
const MOST_UNSURE := 100                       # so many names are looked for ...
const MOST_SAID := 50000                       # ... among so many that the adventure mentions: a quarter of a second

## Names that not every computer can have: Windows has some of its own for devices, and drops dots and blanks at the end. And what
## begins with a dot, as Packer leaves that out. One look at a whole path: there can be 65,535 of them.
static var _odd := RegEx.create_from_string(r'(?i)(^|/)([./]|$)|[ .](/|$)|[\x00-\x1f<>"|?*]|(^|/)\s*(CON|PRN|AUX|NUL|CONIN\$|CONOUT\$|(COM|LPT)[0-9¹²³])\s*([./]|$)')
static var _start := RegEx.create_from_string("(?i)/(?=mod\\.json$|(rm_tile_data|ow_tile_data|data)/)")      # an adventure can begin here. Other programs have assets too
static var _mention := RegEx.create_from_string(r'(?:["/]|\\\\)([^"/\\\x00-\x1F\x80-\x{10FFFF}]*+(?:[^\x00-\x7F]|\\u[0-9A-Fa-f]{4})(?:[^"/\\]++|\\u[0-9A-Fa-f]{4})*+)"')      # in a table: the end of a text or of a path, if it is not all ASCII. Python writes \u00f8 for an ø
static var trash: Callable = _to_bin           # the tests put something else here ...
static var has_bin: Callable = _has_bin        # ... and here

var name := ""                                 # its folder in the zip, and then in mods
var count := 0                                 # files that will be unpacked ...
var left_out: PackedStringArray = []           # ... and those that will not: the game does not read them
var kept := ""                                 # after finish(): the folder in mods that the old one is in now, "" = it is not there
var fault := ""

var _mods := ""
var _zip: FileAccess
var _list_at := 0                              # where the list begins in the zip
var _files: Array = []                         # {path, at, packed, size, sum, method}
var _letters: String = LETTERS[0]
var _unsure: Array = []                        # names of files, as bytes, that do not say that they are UTF-8
var _next := 0
var _bytes := 0
var _done := 0
var _folders := {}                             # those that have been made
var _new_mods := false                         # the folder mods is one of them


## The picker of a phone gives an address (content://...), and not everything that has one can be read from the middle: such a
## zip becomes a file of one's own first, a little at a time.
class Copy:
	var fault := ""
	var file := ""
	var _from: FileAccess
	var _to: FileAccess
	var _done := 0

	func _init(from: String, to: String) -> void:
		file = to
		_from = FileAccess.open(from, FileAccess.READ)
		_to = FileAccess.open(to, FileAccess.WRITE) if _from != null else null
		if _to == null:
			fault = NO_FILE if _from == null else NO_COPY

	## true = there is more to do
	func step() -> bool:
		var until := Time.get_ticks_msec() + BUDGET
		while fault == "" and Time.get_ticks_msec() < until:
			var b := _from.get_buffer(BIT)
			if b.is_empty():
				if _done < _from.get_length():
					fault = NO_FILE
				_to.close()
				if fault == "" and FileAccess.get_size(file) != _done:
					fault = NO_COPY
				return false
			_done += b.size()
			if not _to.store_buffer(b):
				fault = NO_COPY
			elif _done > Packer.MOST_BYTES + MOST_LIST:
				fault = NO_ADVENTURE           # a film perhaps
		return fault == ""

	func part() -> float:
		return minf(1.0, float(_done) / maxi(1, _from.get_length())) if _from != null else 0.0

	## Away with the copy
	func stop() -> void:
		_from = null
		_to = null
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)


# ------------------------------------------------------------------ the list
func open(zip: String, mods: String) -> String:
	_mods = mods
	fault = _look(zip)
	if fault == "" and FileAccess.file_exists(mods.path_join(name)):
		fault = FILE_THERE % name
	if fault == "" and there() != "" and _plain_path(zip).begins_with(_plain_path(mods.path_join(name)) + "/"):
		fault = LIES_INSIDE                    # the game itself has it open: the folder could not step aside
	if fault != "":
		stop()
	return fault


static func _plain_path(p: String) -> String:
	return p.replace("\\", "/").simplify_path().to_lower()


## How far it is, from 0 to 1
func part() -> float:
	return float(_done) / _bytes if _bytes > 0 else float(_next) / maxi(1, count)


func _look(zip: String) -> String:
	_zip = FileAccess.open(zip, FileAccess.READ)
	if _zip == null:
		return NO_FILE
	var size := _zip.get_length()
	var from := maxi(0, size - END_SIZE - 65535)
	var tail := _read(from, size - from)
	var at := _end(tail)
	if at < 0:
		return DAMAGED if size > 4 and _read(0, 4).decode_u32(0) == LOCAL else NO_ZIP
	var n := tail.decode_u16(at + 10)
	var long := tail.decode_u32(at + 12)
	_list_at = tail.decode_u32(at + 16)
	if n == 0xFFFF or long == NOT_IN_32 or _list_at == NOT_IN_32 or tail.decode_u32(at + 4) != 0 or tail.decode_u16(at + 8) != n:
		return ODD                             # zip64, or split into several files
	if _list_at + long > from + at or n * ENTRY_SIZE > long:
		return DAMAGED
	if long > MOST_LIST:
		return TOO_LONG
	var list := _read(_list_at, long)
	var out := _entries(list, n)
	var letters := _which_letters() if out == "" else _letters
	if letters != _letters:
		_letters = letters                     # other names: the whole list is looked at once more
		_files.clear()
		left_out.clear()
		_bytes = 0
		out = _entries(list, n)
	return out


func _read(from: int, long: int) -> PackedByteArray:
	_zip.seek(from)
	return _zip.get_buffer(long)


## The end record stands at the end, but for a comment.
static func _end(tail: PackedByteArray) -> int:
	var at := tail.size() - END_SIZE
	while at >= 0:
		at = tail.rfind(END & 0xFF, at)
		if at < 0 or tail.decode_u32(at) == END and at + END_SIZE + tail.decode_u16(at + 20) == tail.size():
			return at
		at -= 1
	return -1


func _entries(list: PackedByteArray, n: int) -> String:
	if list.size() < n * ENTRY_SIZE:
		return DAMAGED
	var tops := {}                             # the folders at the top
	var seen := {}                             # every path, in small letters
	var bare := false                          # mod.json lies at the top ...
	var loose := false                         # ... or a folder that belongs into an adventure
	var deep := false                          # an adventure lies further down
	var useful := false
	var foreign := 0
	var large := ""
	var at := 0
	for i in n:
		if at + ENTRY_SIZE > list.size() or list.decode_u32(at) != ENTRY:
			return DAMAGED
		var words := at + ENTRY_SIZE
		var long := list.decode_u16(at + 28)
		var end := words + long
		var next := end + list.decode_u16(at + 30) + list.decode_u16(at + 32)
		if next > list.size():
			return DAMAGED
		var letters := list.slice(words, end)
		var ascii := _is_ascii(letters)
		foreign += 0 if ascii else long
		if long > MOST_NAME or foreign > MOST_FOREIGN:
			return TOO_LONG
		var path := (letters.get_string_from_ascii() if ascii else ModFiles.joined(_words(letters, _letters))).replace("\\", "/")      # an older PowerShell writes "\"
		if path == "./":
			at = next
			continue                           # the folder itself: `tar -a -cf x.zip .`
		path = path.trim_prefix("./")
		if path == "" or path[0] == "/" or path.substr(1, 1) == ":" and "/" in path or "/../" in "/%s/" % path:
			return UNSAFE                      # C:/... is a drive; any other ":" is in a name from a Mac, and that file stays out
		var top := path.get_slice("/", 0)
		var inside := path.substr(top.length() + 1)
		var e := {"path": path, "at": list.decode_u32(at + 42), "packed": list.decode_u32(at + 20), "size": list.decode_u32(at + 24),
			"sum": list.decode_u32(at + 16), "method": list.decode_u16(at + 10)}
		var flags := list.decode_u16(at + 8)
		at = next
		if top == "__MACOSX" or path.get_file() == ".DS_Store":
			continue                           # a Mac puts them into every zip
		if not "/" in path:
			bare = bare or path.to_lower() == ModInfo.FILE
			if path.substr(1, 1) == ":":
				left_out.append(path)          # "A: notes.txt"
			continue                           # "how to play NAME.txt": nothing at the top is unpacked
		if path[-1] == "/":
			continue
		tops[top] = true
		if seen.has(path.to_lower()):
			return TWICE
		seen[path.to_lower()] = true
		if not Packer.belongs(inside) or _odd.search(inside) != null:
			left_out.append(inside)
			loose = loose or Packer.belongs(path)
			deep = deep or not useful and _start.search_all(path).any(func(m: RegExMatch) -> bool: return Packer.belongs(path.substr(m.get_end())))
			continue
		if flags & 1 != 0:
			return LOCKED
		if not e.method in [0, 8] or NOT_IN_32 in [e.at, e.packed, e.size]:
			return ODD
		if e.at + LOCAL_SIZE + e.packed > _list_at or (e.size != e.packed if e.method == 0
				else e.size > e.packed * 1032 or e.packed > e.size + e.size / 8 + 1000):      # deflate cannot do more; what it cannot make smaller some programs make larger
			return DAMAGED
		if e.size > Packer.MOST_FILE:
			large = LARGE_FILE % [path.get_file(), ceili(e.size / 1048576.0), Packer.MOST_FILE / 1048576]
		useful = useful or not inside.to_lower() in Packer.WORDS
		_files.append(e)
		_bytes += e.size
		if not ascii and flags & 0x800 == 0 and _unsure.size() < MOST_UNSURE and (_unsure.is_empty()       # one for the folder, which all have ...
				or not _is_ascii(letters.slice(maxi(letters.rfind(0x2F), letters.rfind(0x5C)) + 1))):       # ... and those with such letters of their own
			_unsure.append(letters)
	count = _files.size()
	if not useful:
		return NO_FOLDER if bare or loose else TOO_DEEP if deep else NO_ADVENTURE
	if tops.size() > 1:
		return NO_FOLDER if bare else FOLDERS
	name = tops.keys()[0]
	if not ModInfo.good_name(name) or _odd.search(name) != null:
		return BAD_NAME
	if count > Packer.MOST_FILES or _bytes > Packer.MOST_BYTES:
		return TOO_LARGE % [count, ceili(_bytes / 1048576.0), Packer.MOST_FILES, Packer.MOST_BYTES / 1048576]
	return large


## The engine sorts far quicker than a loop would look at each byte.
static func _is_ascii(b: PackedByteArray) -> bool:
	if b.is_empty():
		return true
	var s := b.duplicate()
	s.sort()
	return s[-1] < 128


## The letters of a name that are not all ASCII. The zip says whether they are UTF-8, but a Mac forgets that.
static func _words(b: PackedByteArray, old: String) -> String:
	var more := 0                              # bytes of a letter that are still to come
	var utf8 := true
	for c in b:
		if c < 128:
			utf8 = utf8 and more == 0
		elif c < 192:
			utf8 = utf8 and more > 0
			more -= 1
		else:
			utf8 = utf8 and more == 0 and c >= 194 and c < 245
			more = 1 if c < 224 else 2 if c < 240 else 3
	if utf8 and more == 0:
		return b.get_string_from_utf8()
	var out := ""
	for c in b:
		out += String.chr(c) if c < 128 else old[c - 128]
	return out


## The letters in which the adventure's own files mention most of the names that do not say theirs: a map mentions its pictures, the
## table of rooms its maps, and the title in mod.json can be the name of the folder. That counts once and not for each file in it: an á
## is the same in three of LETTERS, so they would all be as good, whatever the pictures say.
func _which_letters() -> String:
	var names := LETTERS.map(func(t: String) -> Array: return _unsure.map(func(b: PackedByteArray) -> String: return _words(b, t).replace("\\", "/").trim_prefix("./").to_lower()))
	if names.all(func(n: Array) -> bool: return n == names[0]):
		return LETTERS[0]                      # there are none, or they are UTF-8, as on a Mac
	var said := {}
	var json := JSON.new()
	var left := MOST_TABLE
	var more := MOST_SAID
	for e: Dictionary in _files:
		if e.path.to_lower().ends_with(".json") and e.size <= left:
			left -= e.size
			var b = _content(e)                # a damaged one is told when its turn comes
			var words: String = b.get_string_from_utf8() if b != null else ""
			var m := _mention.search(words)
			while m != null and more > 0:
				var t := m.get_string(1)
				if "\\" in t and json.parse('"%s"' % t) == OK:
					t = json.data
				t = ModFiles.joined(t).to_lower()
				said[t] = true
				said[t.get_basename()] = true
				more -= 1
				m = _mention.search(words, m.get_end())
	var best := 0
	var most := 0
	for i in LETTERS.size():
		var n: int = names[i].filter(func(f: String) -> bool: return said.has(f.get_file().get_basename())).size() + int(said.has(names[i][0].get_slice("/", 0)))
		if n > most:
			best = i
			most = n
	return LETTERS[best]


# ------------------------------------------------------------------ the files
## Unpacks for BUDGET milliseconds. true = there is more to do
func step() -> bool:
	if _zip == null:
		return false
	var until := Time.get_ticks_msec() + BUDGET
	if _next == 0:
		clear(_mods)
		_new_mods = not DirAccess.dir_exists_absolute(_mods)
		if DirAccess.dir_exists_absolute(_mods.path_join(WORK)):
			fault = NOT_EMPTY
			stop()
			return false
		_as_asked()
	while _next < _files.size():
		fault = _unpack(_files[_next])
		if fault != "":
			stop()
			return false
		_done += _files[_next].size
		_next += 1
		if Time.get_ticks_msec() >= until:
			break
	return _next < _files.size()


## Every file gets the capital letters that the game asks for it with: Windows does not mind them, a phone does. Two files that would
## be one then are refused already, as `seen` knows them by their small letters.
func _as_asked() -> void:
	var own := {}                              # maps of rooms, as its table of rooms names them
	for e: Dictionary in _files:
		if e.path.to_lower() == name.to_lower() + "/data/spawns.json" and e.size < MOST_TABLE:
			var j := JSON.new()
			var b = _content(e)                # a damaged one is told when its turn comes
			if b != null and j.parse(b.get_string_from_utf8().trim_prefix("\uFEFF")) == OK and j.data is Dictionary and j.data.get("rooms") is Dictionary:
				for room: Variant in j.data.rooms.values():
					if room is Dictionary and room.get("tile") is String:
						var n := ModFiles.joined(room.tile)
						own[n.to_lower()] = n
	for e: Dictionary in _files:
		e.path = name.path_join(Packer.as_asked(e.path.substr(name.length() + 1), own))


func _unpack(e: Dictionary) -> String:
	var b = _content(e)
	return DAMAGED if b == null else _write(_mods.path_join(WORK).path_join(e.path), b)


## What is in a file of the zip, null = it is damaged
func _content(e: Dictionary) -> Variant:
	var head := _read(e.at, LOCAL_SIZE)
	if head.size() < LOCAL_SIZE or head.decode_u32(0) != LOCAL:
		return null
	var from: int = e.at + LOCAL_SIZE + head.decode_u16(26) + head.decode_u16(28)
	if from + e.packed > _list_at:
		return null
	var b := PackedByteArray()
	if e.size > 0:
		b = _plain(_read(from, e.packed), e)
	return null if b.size() != e.size or e.size == 0 and e.sum != 0 else b


## The engine unpacks gzip, which is the same as in a zip with ten bytes before it, and the sum and the size behind it. It does
## not go beyond the size, and compares the sum. A file that lies in the zip as it is becomes gzip in pieces that are not packed.
static func _plain(b: PackedByteArray, e: Dictionary) -> PackedByteArray:
	if b.size() != e.packed:
		return PackedByteArray()
	var gz := PackedByteArray([0x1F, 0x8B, 8, 0, 0, 0, 0, 0, 0, 255])
	if e.method == 8:
		gz.append_array(b)
	else:
		for i in range(0, b.size(), 65535):
			var long := mini(65535, b.size() - i)
			gz.append_array([1 if i + long == b.size() else 0, long & 255, long >> 8, ~long & 255, (~long >> 8) & 255])
			gz.append_array(b.slice(i, i + long))
	var end := gz.size()
	gz.resize(end + 8)
	gz.encode_u32(end, e.sum)
	gz.encode_u32(end + 4, e.size)
	return gz.decompress(e.size, FileAccess.COMPRESSION_GZIP)


func _write(file: String, b: PackedByteArray) -> String:
	var folder := file.get_base_dir()
	if not _folders.has(folder):
		if DirAccess.make_dir_recursive_absolute(folder) != OK or not DirAccess.dir_exists_absolute(folder):
			return NO_ROOM
		_folders[folder] = true
	if FileAccess.file_exists(file):           # two names that are one to this computer
		return TWICE
	var f := FileAccess.open(file, FileAccess.WRITE)
	if f == null and not DirAccess.dir_exists_absolute(folder):
		return GONE                            # it has been there
	if f == null or not b.is_empty() and not f.store_buffer(b):
		return NO_ROOM
	f.close()
	return "" if FileAccess.get_size(file) == b.size() else NO_ROOM


# ------------------------------------------------------------------ in its place
## The adventure of this name that is there already, as its folder is written, "" = none. Windows does not mind capital letters.
func there() -> String:
	var all := DirAccess.get_directories_at(_mods) if DirAccess.dir_exists_absolute(_mods) else PackedStringArray()
	var n := ModInfo._as_written(name, all)
	return n if all.has(n) else ""


## Everything is unpacked: mods/.unpacking/NAME becomes mods/NAME. One that was there steps aside as "NAME (old)", and goes into
## the recycle bin only when the new one stands in its place: if the computer is switched off in between, it is still there for
## everybody to see. If the bin does not take it, it stays there (`kept`): it can be the work of months. The new one takes over
## the capital letters of its folder, as those of the saves are the same.
func finish(replace := false) -> String:
	fault = ""
	if _zip == null or _next < _files.size():
		fault = DAMAGED
	elif not _files.all(_is_written):
		fault = GONE
	var old := there()
	var place := _mods.path_join(old if old != "" else name)
	var aside := ""
	if fault == "" and FileAccess.file_exists(place):
		fault = FILE_THERE % name              # it would be deleted without a word
	if fault == "" and old != "":
		aside = _mods.path_join(_free(old))
		fault = THERE % old if not replace else "" if _rename(place, aside) else IN_USE % old
	if fault == "" and not _rename(_mods.path_join(WORK).path_join(name), place):
		fault = NO_ROOM
		if aside != "" and not _rename(aside, place):
			kept = aside.get_file()
			fault = ASTRAY % kept
	elif fault == "" and aside != "":
		if _is_link(aside):
			DirAccess.remove_absolute(aside)   # it leads to where somebody works on it: that stays
		else:
			trash.call(aside)
		if DirAccess.dir_exists_absolute(aside):
			kept = aside.get_file()            # whatever the bin says. It is not for us to delete it
	stop()
	return fault


## Another copy of the game that opens its page clears mods/.unpacking; something that looks for viruses can take a file away.
func _is_written(e: Dictionary) -> bool:
	var file := _mods.path_join(WORK).path_join(e.path)
	return FileAccess.file_exists(file) and FileAccess.get_size(file) == e.size


## On a stick or on another computer there is no recycle bin. Windows then deletes for good and says that all is well; where
## it has a bin there is this folder.
static func _has_bin(folder: String) -> bool:
	return not OS.has_feature("windows") or folder.substr(1, 2) == ":/" and DirAccess.dir_exists_absolute(folder.left(3) + "$Recycle.Bin")


static func _to_bin(folder: String) -> Error:
	return OS.move_to_trash(folder) if has_bin.call(folder) else ERR_UNAVAILABLE


static func _is_link(folder: String) -> bool:
	var d := DirAccess.open(folder.get_base_dir())
	return d != null and d.is_link(folder.get_file())


## What the old one will be called in mods, "" = it goes into the recycle bin
func stays_as(old: String) -> String:
	return "" if has_bin.call(_mods.path_join(old)) else _free(old)


func _free(old: String) -> String:
	var n := 1
	while true:
		var out := old.left(50) + (" (old)" if n == 1 else " (old %d)" % n)
		if not DirAccess.dir_exists_absolute(_mods.path_join(out)) and not FileAccess.file_exists(_mods.path_join(out)):
			return out
		n += 1
	return ""


## A program that looks for viruses can have the new files open for a moment.
static func _rename(from: String, to: String) -> bool:
	for i in 10:
		if DirAccess.rename_absolute(from, to) == OK:
			return true
		OS.delay_msec(30)
	return false


## Lets go of the zip; what is not in its place yet goes away.
func stop() -> void:
	_zip = null
	clear(_mods)
	if _new_mods:
		DirAccess.remove_absolute(_mods)       # only if there is nothing in it


## Nothing is left of an adventure that was only half unpacked, also when the program ended meanwhile.
static func clear(mods: String) -> void:
	var work := mods.path_join(WORK)
	if DirAccess.dir_exists_absolute(work):
		_remove(work)


## A folder of ours with everything in it. Of a link only the link goes, and not what it leads to.
static func _remove(folder: String) -> void:
	var d := DirAccess.open(folder) if not _is_link(folder) else null
	if d != null:
		d.include_hidden = true
		for f in d.get_files():
			if d.remove(f) != OK:
				FileAccess.set_read_only_attribute(folder.path_join(f), false)
				d.remove(f)
		for f in d.get_directories():
			if d.is_link(f):
				d.remove(f)
			else:
				_remove(folder.path_join(f))
	DirAccess.remove_absolute(folder)
