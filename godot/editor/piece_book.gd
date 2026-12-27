class_name PieceBook
## Tiles that the person keeps to use again, for all adventures: user://editor_pieces.json, {"pieces": [{name, w, h,
## parts}]}. `parts` is what RoomView copies: name of the layer -> [picture, tile, turns] for each cell, [] = no tile.
## The file is read anew each time: another editor may be open and write it too. That one may be newer than this one:
## what is not known here stays in the file as it is.

static var file := "user://editor_pieces.json"
static var fault := ""                         # what was wrong the last time, for the person; "" = nothing
static var _hands_off := false                 # what is in the file now would be lost if it were written
static var _table := {}                        # the file without its pieces


static func _path() -> String:
	return ProjectSettings.globalize_path(file)


static func _is_table(d: Variant) -> bool:
	return d is Dictionary and d.get("pieces") is Array


## The file to read, "" = there is none. If it is missing because the program ended while it wrote (ModProject.write):
## the new text if that is whole, else the one from before
static func _source() -> String:
	if FileAccess.file_exists(_path()):
		return _path()
	var out := ""
	for end in [".tmp", ".bak"]:
		if FileAccess.file_exists(_path() + end):
			out = _path() + end
			if _is_table(ModProject._parse(ModFiles.read(out))):
				break
	return out


## What is damaged is left out here. The file is kept beside the new one then, as ModProject does it.
static func all() -> Array:
	fault = ""
	_hands_off = false
	_table = {}
	var from := _source()
	if from == "":
		return []
	var f := FileAccess.open(from, FileAccess.READ)
	if f == null:
		fault = "%s cannot be opened." % from
		_hands_off = true
		return []
	var d = ModProject._parse(f.get_as_text().trim_prefix("\uFEFF"))
	f.close()
	if from.ends_with(".bak"):
		fault = "%s was missing. The pieces are those of %s." % [_path(), from.get_file()]
	var whole := _is_table(d)
	var list: Array = d.pieces if whole else []
	var good := list.filter(_good)
	if whole:
		_table = ModProject._whole(d.merged({"pieces": []}, true))
	if not whole or good.size() < list.size():
		var kept := ModProject._keep(from, "damaged")
		_hands_off = kept == ""
		fault = "%s%s is damaged, " % ["A part of " if not good.is_empty() else "", from]
		fault += "and it could not be copied." if kept == "" else "it is kept as %s." % kept.get_file()
	return good.map(_whole)


static func _good(e: Variant) -> bool:
	return e is Dictionary and e.get("name") is String and e.get("w") is float and e.get("h") is float and e.w >= 1 and e.h >= 1 \
		and e.get("parts") is Dictionary and not e.parts.is_empty() \
		and e.parts.values().all(func(l: Variant) -> bool: return l is Array and l.size() == int(e.w) * int(e.h) and l.all(_good_code))


static func _good_code(c: Variant) -> bool:
	return c is Array and (c.is_empty() or c.size() == 3 and c[0] is String and c[1] is float and c[2] is float)


## JSON makes every number a float; the brush compares and counts with whole ones
static func _whole(e: Dictionary) -> Dictionary:
	var parts := {}
	for k: String in e.parts:
		parts[k] = e.parts[k].map(func(c: Array) -> Array: return [c[0], int(c[1]), int(c[2])] if not c.is_empty() else [])
	return ModProject._whole(e.merged({"parts": {}}, true)).merged({"w": int(e.w), "h": int(e.h), "parts": parts}, true)


## The layers have to stay in their order: that is how they lie one over the other.
static func _put(list: Array) -> bool:
	if _hands_off:
		return false
	if _source().ends_with(".tmp"):            # all that there is: the new text must not be written over it
		DirAccess.rename_absolute(_path() + ".tmp", _path())
	if not ModProject.write(_path(), JSON.stringify(_table.merged({"pieces": list}, true), "", false)):
		fault = "%s could not be written." % _path()
		return false
	return true


## `brush` as RoomView._taken makes it. False = it is not on the disk, `fault` says why; so with the other two.
static func keep(name: String, brush: Dictionary) -> bool:
	return _put(all() + [{"name": name}.merged(brush)])


static func rename(i: int, name: String) -> bool:
	var list := all()
	list[i].name = name
	return _put(list)


static func drop(i: int) -> bool:
	var list := all()
	list.remove_at(i)
	return _put(list)
