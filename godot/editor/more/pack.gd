extends RefCounted
## File, "Pack as a zip to share...": the adventure as it is now, as NAME.zip beside its folder (Packer)

var ed: Editor


func _init(editor: Editor) -> void:
	ed = editor
	ed.menu.add("File", [[], ["Pack as a zip to share...", start]])


## As Editor.save(), but what became of files that were changed outside is said together with the zip.
func start() -> void:
	ed._commit_line()
	var fault := ed.p.save()
	var news := ed.p.news()
	if fault != "":
		ed.say(" ".join([fault, news]).strip_edges())
		return
	var zip := ModInfo.home().path_join(ed.p.name + ".zip")
	if FileAccess.file_exists(zip):
		if news != "":                         # also for somebody who says No
			ed.say(news)
		ed.sure("There is already a %s. Replace it?" % zip.get_file(), _pack.bind(zip, news))
	else:
		_pack(zip, news)


static func _some(files: Array) -> String:
	return files[0] + (" and %d more" % (files.size() - 1) if files.size() > 1 else "")


## Why each of `others` has stayed here, a sentence for each reason
static func _not_in_it(others: Array) -> PackedStringArray:
	var out: PackedStringArray = []
	var long := others.filter(Packer.too_long)
	var colon := others.filter(func(f: String) -> bool: return ":" in f and Packer.belongs(f.replace(":", " ")))      # on a Mac the game reads it. No table has a blank in its name
	others = others.filter(func(f: String) -> bool: return not f in long and not f in colon)
	if not long.is_empty():
		out.append("Not in it: %s, with a name of more than %d letters or in too many folders." % [_some(long), Packer.MOST_LETTERS])
	if not colon.is_empty():
		out.append("Not in it: %s, with a \":\" in the name, which not every computer can have." % _some(colon))
	if not others.is_empty():
		out.append("Not in it: %s, which the game does not read." % _some(others))
	return out


func _pack(zip: String, news: String) -> void:
	var fault := Packer.pack(ed.p.name, ed.p.folder, zip)
	if fault != "":
		ed.say(" ".join([fault, news]).strip_edges())
		return
	var said: PackedStringArray = ["Packed: %s." % zip]
	if news != "":                             # first: the end of a long line is cut off
		said.insert(0, news)
	var wrong := RoomBook.problems(ed.p).size() + OWBook.problems(ed.p).size() + ed.p.damaged.size()
	if wrong > 0:
		said.append("File, Look for problems still lists at least %d." % wrong)
	said.append_array(_not_in_it(Array(Packer.others(ed.p.folder))))
	ed.say(" ".join(said))
	if DisplayServer.get_name() != "headless":
		OS.shell_show_in_file_manager(zip)
