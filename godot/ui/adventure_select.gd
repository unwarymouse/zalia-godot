class_name AdventureSelect
extends FileSelect
## The port's own page over the file select: which adventure is played. The original stands first, then every folder in mods.
## The row ADVENTURE of the REGISTER page opens it, and B on SELECT, as nobody gets to REGISTER with three files. B, or choosing
## what runs, leads back there, where all is as it was. Choosing another one starts the program again with it, and that start
## goes straight to its file select (ModInfo.choose, StartAgain).
##
## It is a page of the file select in its looks: frame, fairy, sounds and cursor come from there. Like there, tick() is the
## logic, layout() works out what is to be seen and _draw() only paints it. main.gd reads `leave`.
##
## The last line adds an adventure: the window of the system for a file, then Unpacker, a piece for every picture.

enum Doing { LIST, PICKING, COPYING, ASKING, UNPACKING, STARTING, OVER }

const EXAMPLE := "example"                     # comes with the game
const ADD := "ADD AN ADVENTURE (ZIP)"
const RUNNING := "RUNNING"
const OK_KEYS := "START/ENTER: "
const BACK_KEYS := "XBOX-B/BACKSPACE: "
const LIKE := {"A": "ÀÁÂÃÄÅĀĂĄ", "AE": "Æ", "C": "ÇĆČ", "D": "ĎÐ", "E": "ÈÉÊËĒĖĘĚ", "G": "ĞĢ", "I": "ÌÍÎÏĪĮİ", "L": "ŁĻĽ", "N": "ÑŃŅŇ", "O": "ÒÓÔÕÖØŌŐ", "OE": "Œ",
	"R": "ŔŘ", "S": "ŚŞŠȘ", "SS": "ßẞ", "T": "ŢŤȚ", "U": "ÙÚÛÜŪŮŰŲ", "Y": "ÝŸ", "Z": "ŹŻŽ", "'": "’‘`´\"“”„", "-": "–—"}      # the font has no other letters
const THE_OLD := " THE OLD ONE IS NOW IN MODS/%s."
const NOT_WRITTEN := "WHAT YOU CHOSE CANNOT BE WRITTEN DOWN. IS THE DISK FULL?"
const ONE_TOO_DEEP := "THE ADVENTURE LIES ONE FOLDER TOO DEEP. PUT WHAT IS IN MODS/%s/%s INTO MODS/%s."
const NOTHING_IN_IT := "THERE IS NO ADVENTURE IN MODS/%s: NO MOD.JSON, AND NO FOLDER SUCH AS DATA OR ASSETS."
const COPY := "user://adding.zip"              # of a zip that is no file (Unpacker.Copy)
const DARK := CUE_COVER_STOP_0A                # frames until the page is there, as in the file select
const SAID := 40                               # frames that "STARTING ..." stands there
const QUIET := 40                              # frames without keys after the window for the file. The Esc that closed it can still be
                                               # held down, and comes here as soon as it repeats: it would end the game

# --- layout: a frame of 40 x 25 tiles with the headline in its upper edge, below it three lines for what there is to say and
# one for the buttons ---
const X := 80
const Y := 16
const CLMS := 40
const ROWS := 25
const TEXT_X := X + 32
const LIST_Y := Y + 20
const SHOWN := 7                               # so many adventures at a time ...
const PITCH := 24                              # ... each in two lines
const LETTERS := 34                            # as many fit into a line of the 8 px font
const SMALL_LETTERS := 36                      # ... and of the small one, beside RUNNING
const SAY_Y := Y + ROWS * 8 + 6
const KEYS_Y := 258
const ASK_Y := Y + 104                         # NO, and YES below it

static var can_add := DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE)
static var picker: Callable = _ask_for_file    # the tests put something else here
static var renewed := false                    # what runs was replaced: it has to start again

var entries: Array = []                        # {name: folder, "" = the original; title, small: as they are drawn}
var cursor := 0
var top := 0                                   # the first one in sight
var said := ""                                 # below the frame, until the next key
var doing := Doing.LIST
var leave := false                             # back to the file select
var quiet := 0                                 # so many frames no key counts; main.gd heeds it for its own ones
var yes := false                               # the answer under the cursor, while it asks

var _new: Unpacker
var _copy: Unpacker.Copy
var _worked := -1                              # the picture for which something was unpacked last


## Is there anything to choose? Without an adventure of one's own there is not. In an adventure there always is: the original.
static func can_open() -> bool:
	if ModInfo.fixed:
		return false
	return OS.has_feature("mobile") or running() != "" or Array(ModInfo.all()).any(func(n: String) -> bool:
		return n != EXAMPLE and ModInfo.good_name(n))


## Why the folder `n` of mods cannot be played, "" = it can
static func fault_in(n: String) -> String:
	var folder := ModInfo.home().path_join(n)
	if ModInfo.is_adventure(folder):
		return ""
	var d := ModInfo.one_deeper(folder)
	return NOTHING_IN_IT % cut(plain(n), 34) if d == "" else ONE_TOO_DEEP % [cut(plain(n), 16), cut(plain(d), 16), cut(plain(n), 16)]


## The adventure of this start, "" = the original
static func running() -> String:
	return ModInfo.names[0] if not ModInfo.names.is_empty() else ""


## ... and its title, as the window has it
static func running_title() -> String:
	var t := ModInfo.one_line(ModInfo.text("title"))
	return plain(t if t != "" else running() if running() != "" else "ZALIA")


## The pad's B, and on the keyboard Backspace as on the pages of RANDO
static func back_pressed() -> bool:
	return GameInput.other1_pressed or GameInput.key_pressed(KEY_BACKSPACE)


# ------------------------------------------------------------------ the list
## In the letters of the game's fonts; "?" for one that they do not have
static func plain(t: String) -> String:
	var out := ""
	for c in ModFiles.joined(t).to_upper():
		if not c in UIFont.CHARSET:
			var like := LIKE.keys().filter(func(k: String) -> bool: return c in LIKE[k])
			c = like[0] if not like.is_empty() else "?"
		out += c
	return out


## A sentence ends with one point, also after a title that was cut
static func full_stop(t: String) -> String:
	return t if t.ends_with(".") else t + "."


static func cut(t: String, letters: int) -> String:
	return t if t.length() <= letters else t.left(letters - 3) + "..."


func read_list() -> void:
	entries = []
	var count := {"ZALIA": 1}                  # title -> so many have it
	for n in ModInfo.all():
		if ModInfo.good_name(n):
			var about := ModInfo.about(ModInfo.home().path_join(n))
			var title := plain(about.title if about.title != "" else n)
			entries.append({"name": n, "title": title, "author": plain(about.author)})
			count[title] = count.get(title, 0) + 1
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var by_title: int = a.title.naturalnocasecmp_to(b.title)      # "Part 2" before "Part 10"
		return by_title < 0 or by_title == 0 and a.name.naturalnocasecmp_to(b.name) < 0)
	for e: Dictionary in entries:
		var small: PackedStringArray = []
		if count[e.title] > 1:
			small.append("IN MODS/" + plain(e.name))
		if e.author != "":
			small.append("BY " + e.author)
		e.title = cut(e.title, LETTERS)
		e.small = cut(", ".join(small), SMALL_LETTERS)
	entries.push_front({"name": "", "title": "ZALIA", "small": "THE ORIGINAL GAME"})
	if can_add:
		entries.append({"name": "", "title": ADD, "small": ""})


## The cursor on the adventure `n`, on the original if it is not there
func stand_on(n: String) -> void:
	cursor = 0
	for i in entries.size():
		if entries[i].name == n and n != "":
			cursor = i


func _on_add() -> bool:
	return can_add and cursor == entries.size() - 1


# ------------------------------------------------------------------ per frame
func open() -> void:
	doing = Doing.LIST
	leave = false
	covered = true
	timer = 0
	said = ""
	Unpacker.clear(ModInfo.home())             # the program may have ended in the middle of it
	if FileAccess.file_exists(COPY):
		DirAccess.remove_absolute(COPY)
	read_list()
	stand_on(running())


func _exit_tree() -> void:
	_put_down()


func tick() -> void:
	timer += 1
	if (timer & 3) == 0:
		fairy_frame = 1 - fairy_frame
	if covered:
		covered = timer < DARK
	elif doing in [Doing.COPYING, Doing.UNPACKING]:
		_work()
	elif doing == Doing.STARTING:
		_starting()
	elif quiet == 0 and doing == Doing.LIST:
		_list_keys()
	elif quiet == 0 and doing == Doing.ASKING:
		_ask_keys()
	quiet = maxi(0, quiet - 1)
	top = clampi(top, cursor - SHOWN + 1, cursor)
	queue_redraw()


func _list_keys() -> void:
	var dir := _cursor_v_dir()
	if dir == 0 and GameInput.magic_pressed:
		dir = 1
	if dir != 0:
		cursor = posmod(cursor + dir, entries.size())
		said = ""
		_sfx("_CursorFileSelect")
	elif back_pressed():
		if renewed:                            # nobody plays on with half of the old one: it starts again
			stand_on(running())
			_choose(entries[cursor])
		else:
			_sfx(FileSelectRando.SND_CONFIRM)
			leave = true
	elif GameInput.pause_pressed or GameInput.jump_pressed:
		said = ""
		if _on_add():
			_pick()
		else:
			_choose(entries[cursor])


func _choose(e: Dictionary) -> void:
	if e.name != "" and not ModInfo.all().has(e.name):
		said = "'%s' IS NOT THERE ANY MORE." % cut(e.title, 24)
		read_list()
		cursor = mini(cursor, entries.size() - 1)
	elif e.name != "" and fault_in(e.name) != "":
		said = fault_in(e.name)
	elif e.name == running() and not renewed:
		ModInfo.forget_choice()                # one that still waits for the player to start the game again
		leave = true
	elif not StartAgain.possible():
		said = "START THE GAME AGAIN TO PLAY " + full_stop(e.title) if ModInfo.choose(e.name) else NOT_WRITTEN
	else:
		_sfx(FileSelectRando.SND_CONFIRM)
		said = "STARTING %s ..." % e.title.trim_suffix("...")
		doing = Doing.STARTING
		timer = 0


## Written down only now: somebody who closes the window until then has not chosen anything.
func _starting() -> void:
	if timer < SAID:
		return
	if ModInfo.choose(entries[cursor].name):
		doing = Doing.OVER
		StartAgain.go(get_tree())
	else:
		doing = Doing.LIST
		said = NOT_WRITTEN


# ------------------------------------------------------------------ adding one
static func _ask_for_file(then: Callable) -> Error:
	return DisplayServer.file_dialog_show("Add an adventure", OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS), "", false,
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, ["*.zip;Zip;application/zip"], then)


## Until the window for the file has answered the page takes no key, also none that ends the program: a pad goes on sending
## while somebody steers that window with it.
func _pick() -> void:
	_sfx(FileSelectRando.SND_CONFIRM)
	doing = Doing.PICKING
	said = "CHOOSE THE ZIP IN THE WINDOW THAT HAS OPENED."      # it can lie behind the game if somebody clicks on that
	if picker.call(_picked) != OK:
		doing = Doing.LIST
		said = "NO FILE CAN BE CHOSEN HERE. UNPACK THE ZIP YOURSELF INTO THE FOLDER MODS."


func _picked(ok: bool, files: PackedStringArray, _filter: int) -> void:
	if doing != Doing.PICKING:
		return
	doing = Doing.LIST
	said = ""
	quiet = QUIET
	if not ok or files.is_empty():
		return
	_new = Unpacker.new()
	if "://" in files[0]:
		_copy = Unpacker.Copy.new(files[0], COPY)
		doing = Doing.COPYING
	else:
		_look_into(files[0])


func _look_into(file: String) -> void:
	yes = false
	var fault := _new.open(file, ModInfo.home())
	if fault != "":
		_put_down(fault)
	else:
		doing = Doing.UNPACKING if _new.there() == "" else Doing.ASKING


func _ask_keys() -> void:
	if back_pressed() or (not yes and (GameInput.pause_pressed or GameInput.jump_pressed)):
		_sfx(FileSelectRando.SND_CONFIRM)
		_put_down("NOTHING WAS CHANGED.")
	elif GameInput.pause_pressed or GameInput.jump_pressed:
		_sfx(FileSelectRando.SND_CONFIRM)
		doing = Doing.UNPACKING
	elif _cursor_v_dir() != 0 or GameInput.magic_pressed:
		yes = not yes
		_sfx("_CursorFileSelect")


func _work() -> void:
	if quiet == 0 and back_pressed():
		_sfx(FileSelectRando.SND_CONFIRM)
		_put_down("STOPPED. NOTHING WAS ADDED.")
		return
	if _worked == Engine.get_process_frames():
		return                                 # else the game makes up for lost time with step after step, and shows nothing
	_worked = Engine.get_process_frames()
	if doing == Doing.COPYING:
		if not _copy.step():
			if _copy.fault != "":
				_put_down(_copy.fault)
			else:
				_look_into(COPY)
	elif not _new.step():
		var fault := _new.fault if _new.fault != "" else _new.finish(yes)
		if fault == "":
			_added()
			return
		var kept := _new.kept
		_put_down(fault)
		read_list()                            # the old one can have another name now
		if kept != "":
			stand_on(kept)
		cursor = mini(cursor, entries.size() - 1)


func _added() -> void:
	var n := _new.there()
	var out := _new.left_out.size()
	renewed = renewed or n == running()
	read_list()
	stand_on(n)
	_put_down("ADDED: " + full_stop(entries[cursor].title) + (THE_OLD % _new.kept if _new.kept != "" else "") + ("" if out == 0 else " A FILE IN THE ZIP IS NOT FOR THE GAME AND WAS LEFT OUT." if out == 1
		else " %d FILES IN THE ZIP ARE NOT FOR THE GAME AND WERE LEFT OUT." % out))
	_sfx("_ItemDrop")


## Back to the list, with this below it. Nothing is left lying about.
func _put_down(message := "") -> void:
	if _new != null:
		_new.stop()
		doing = Doing.LIST
		said = message
	if _copy != null:
		_copy.stop()
	_new = null
	_copy = null


# ------------------------------------------------------------------ what there is to be seen
func fairy_y() -> int:
	if doing == Doing.ASKING:
		return ASK_Y + (PITCH if yes else 0) + 5
	return LIST_Y + (cursor - top) * PITCH + (9 if entries[cursor].small != "" else 5)


## Everything but the frame and the fairy, as elements of RandoUI
func layout() -> Array:
	var head := " CHOOSE AN ADVENTURE "
	var out := [RandoUI.rect(240 - head.length() * 4, Y, head.length() * 8, 8, C_BLK1),
		RandoUI.text(240 - head.length() * 4, Y, head, RandoUI.GAME, RandoUI.MENU1)]
	match doing:
		Doing.ASKING: _layout_question(out)
		Doing.COPYING: _layout_work(out, "READING THE ZIP", _copy.part())
		Doing.UNPACKING: _layout_work(out, "UNPACKING", _new.part())
		_: _layout_list(out)
	var words := Array(plain(said).split(" ")).map(func(w: String) -> String: return cut(w, 40))      # a folder can have a long name
	RandoUI.wrapped(out, X, X + CLMS * 8, SAY_Y, " ".join(words), RandoUI.FONT2, RandoUI.MENU1)
	var keys := keys_line()
	out.append(RandoUI.text(240 - keys.length() * 3, KEYS_Y, keys, RandoUI.FONT2, RandoUI.DARK0))
	return out


func _layout_list(out: Array) -> void:
	for i in range(top, mini(top + SHOWN, entries.size())):
		var e: Dictionary = entries[i]
		var y := LIST_Y + (i - top) * PITCH
		out.append(RandoUI.text(TEXT_X, y, e.title, RandoUI.GAME, RandoUI.MENU1))
		out.append(RandoUI.text(TEXT_X, y + 10, e.small, RandoUI.FONT2, RandoUI.DARK0))
		if e.name == running() and e.title != ADD:
			out.append(RandoUI.text(X + CLMS * 8 - 16 - RUNNING.length() * 6, y + 10, RUNNING, RandoUI.FONT2, RandoUI.ORG))
	if top > 0:
		out.append(RandoUI.spr(240, Y + 13, "spr_arrow_6_up", RandoUI.MENU1))
	if top + SHOWN < entries.size():
		out.append(RandoUI.spr(240, Y + ROWS * 8 - 13, "spr_arrow_6_dwn", RandoUI.MENU1))


## The adventure that is there can be somebody's own work: its folder is named, and what becomes of it.
func _layout_question(out: Array) -> void:
	var old := _new.there()
	var title := plain(old)
	for e: Dictionary in entries:
		if e.name == old:
			title = e.title
	var words := cut(title, LETTERS - 2)
	if title != plain(old):
		words += "{IN MODS/%s" % cut(plain(old), 25)
	var y := RandoUI.wrapped(out, TEXT_X, X + CLMS * 8 - 8, Y + 32, words + "{IS THERE ALREADY. REPLACE IT?", RandoUI.GAME, RandoUI.MENU1)
	var stays := plain(_new.stays_as(old))
	var sign_at := stays.rfind(" (")           # "(OLD 2)" has to be seen whole
	RandoUI.wrapped(out, TEXT_X, X + CLMS * 8 - 8, y + 10, "ITS SAVES STAY. " + ("THE OLD ONE IS GONE THEN." if OS.has_feature("mobile")
		else "THE OLD ONE STAYS AS %s%s." % [cut(stays.left(sign_at), 40), stays.substr(sign_at)] if stays != ""
		else "THE OLD ONE GOES INTO THE %s." % ("RECYCLE BIN" if OS.has_feature("windows") else "TRASH")), RandoUI.FONT2, RandoUI.DARK0)
	out.append(RandoUI.text(TEXT_X, ASK_Y, "NO", RandoUI.GAME, RandoUI.MENU1))
	out.append(RandoUI.text(TEXT_X, ASK_Y + PITCH, "YES", RandoUI.GAME, RandoUI.MENU1))


func _layout_work(out: Array, what: String, part: float) -> void:
	var wide := CLMS * 8 - 64
	out.append(RandoUI.text(TEXT_X, Y + 72, what + " ...", RandoUI.GAME, RandoUI.MENU1))
	out.append(RandoUI.rect(TEXT_X, Y + 88, wide, 8, RandoUI.DARK0[1]))
	out.append(RandoUI.rect(TEXT_X, Y + 88, int(wide * part), 8, RandoUI.MENU1[0]))
	out.append(RandoUI.text(TEXT_X, Y + 104, "%d %%" % int(part * 100), RandoUI.GAME, RandoUI.MENU1))


## Which button does what
func keys_line() -> String:
	match doing:
		Doing.LIST: return OK_KEYS + ("CHOOSE THE FILE" if _on_add() else "PLAY") + "   " + BACK_KEYS + "BACK"
		Doing.ASKING: return OK_KEYS + "CHOOSE   " + BACK_KEYS + "BACK"
		Doing.COPYING, Doing.UNPACKING: return BACK_KEYS + "STOP"
	return ""


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), C_BLK1)
	if covered:
		return
	_draw_frame(X, Y, CLMS, ROWS)
	RandoUI.paint(self, layout())
	if not doing in [Doing.COPYING, Doing.UNPACKING]:
		_draw_fairy(X + 20, fairy_y())
