class_name ModProject
extends RefCounted
## The mod that is open in the editor: every table and map as the game would read it (ModFiles), changed only
## through put(), so that every change can be taken back. save() writes what differs from the built-in files and
## nothing else, and only into the folder of the mod.
## The files may also be written by hand or by Tiled while they are open here. What was changed only there is taken
## over (take_over); a file that is damaged, or was changed on both sides, is kept beside the new one (save).

signal changed(paths: Array)                   # what is in these files is not the same as before
signal state                                   # undo list, or saved or not

const MOD := "mod.json"                        # stands beside the tables, not among them
const STEPS := 300
const MAPS := 100                              # so many maps of rooms are kept that are as the program has them
static var GONE := RefCounted.new()            # put(path, keys, GONE) takes an entry away

var name := ""
var folder := ""
var _own := {}                                 # path -> what the program has, null = nothing
var _now := {}                                 # path -> as it is in the editor
var _maps := {}                                # the maps among them that _forget() looks at, the one asked for last at the end
var _undo: Array[Dictionary] = []              # {id, label, sets: [[path, keys, before, after], ...]}
var _redo: Array[Dictionary] = []
var _step := {}
var _depth := 0
var _id := 0
var _saved := 0                                # step after which all was on the disk, -1 = none
var _dropped := 0                              # the last step for which there was no more room in the list
var _files := {}                               # path -> true: the mod had a file for it at the start
var _touched := {}                             # path -> true: changed since the start of the editor
var _disk := {}                                # path -> [time and size, text] of its file when it was last read or written
var _wrote := {}                               # path -> its text_of() at that time, for what is in _touched
var _lost := {}                                # path -> true: its file was damaged outside, only here is it whole
var damaged := {}                              # path -> why its file, or a part of it, is not used
var _news: PackedStringArray = []              # what became of files, for the person: news()


## Opens the folder of the mod and makes it if it is not there. "" = done, else what is wrong.
func open(mod_name: String, title := "") -> String:
	name = mod_name
	folder = ModInfo.home().path_join(mod_name)
	if not DirAccess.dir_exists_absolute(folder) and DirAccess.make_dir_recursive_absolute(folder) != OK:
		return "The folder %s cannot be made." % folder
	ModFiles.set_roots([folder])
	for d in ModFiles.DIRS.slice(0, 3):
		_find_files(folder.path_join(d[1]), d[0])
	for path: String in _files.keys() + [MOD]:
		if _fault(path) != "":
			data(path)
	if not damaged.is_empty():
		_news.append("Damaged, but kept: %s." % ", ".join(damaged.keys().map(func(path: String) -> String: return "%s (%s)" % [path.get_file(), damaged[path]])))
	if not FileAccess.file_exists(folder.path_join(MOD)):
		put(MOD, ["title"], title if title != "" else mod_name)
		var fault := save()
		_undo.clear()
		_saved = 0
		return fault
	return ""


func _find_files(dir: String, res: String) -> void:
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".json"):
				_files[res.path_join(f)] = true
		for d in DirAccess.get_directories_at(dir):
			_find_files(dir.path_join(d), res.path_join(d))


func own(path: String) -> Variant:
	data(path)
	return _own[path]


## The table or map, null = there is none. Not to be changed, that is what put() is for.
func data(path: String) -> Variant:
	if not _now.has(path):
		_own[path] = {} if path == MOD else _parse(ModFiles.read(path))
		# One that was let go (_forget) is again as it was. If somebody has made a file for it since, take_over() tells.
		_now[path] = _copy(_own[path]) if _disk.has(path) else _read(path)
		if path.begins_with(ModFiles.DIRS[0][0]) and _now[path] != null:
			_maps[path] = true
			_forget()
	elif _maps.erase(path):
		_maps[path] = true
	return _now[path]


## All maps of the rooms together take more than a GB. So those that nobody has asked for the longest time are let go, but
## only if they are as the program has them and have no file in the mod: then data() can read them again. Not in the
## middle of a step: what it has asked for is what it writes to.
func _forget() -> void:
	if _depth > 0:
		return
	for path: String in _maps.keys().slice(0, maxi(0, _maps.size() - MAPS)):
		_maps.erase(path)
		if not _touched.has(path) and _disk[path][0] == "" and _same(_now[path], _own[path]):
			_own.erase(path)
			_now.erase(path)


## The table or map as the files say it now
func _read(path: String) -> Variant:
	var file := file_of(path)
	_disk[path] = [_stamp(file), ModFiles.read(file)]
	ModFiles._known.erase(path)                # it looks at whole seconds only
	ModFiles.refused.erase(file)
	var why := _fault(path)
	if why != "":
		damaged[path] = why
	else:
		damaged.erase(path)
	var v = _parse(_disk[path][1] if path == MOD else ModFiles.text(path))
	return v if v != null and (path != MOD or v is Dictionary) else _copy(_own[path])


## Why the file for `path`, or a part of it, is not used, "" = nothing is wrong
func _fault(path: String) -> String:
	var file := file_of(path)
	if path != MOD:
		ModFiles.text(path)
		return ModFiles.refused.get(file, "")
	var j := JSON.new()
	if not FileAccess.file_exists(file):
		return ""
	if j.parse(ModFiles.read(file)) != OK:
		return "line %d: %s" % [j.get_error_line() + 1, j.get_error_message()]
	return "" if j.data is Dictionary else "it has to be a table { }"


## Time and size of a file, "" = it is not there. The time is in whole seconds: a file that was written just now is
## another one each time, as it could be written once more within the same second.
static func _stamp(file: String) -> String:
	if not FileAccess.file_exists(file):
		return ""
	var t := FileAccess.get_modified_time(file)
	return "%d %d %d" % [t, FileAccess.get_size(file), Time.get_ticks_usec() if Time.get_unix_time_from_system() - t < 2 else 0]


static func _parse(t: String) -> Variant:
	var j := JSON.new()                        # JSON.parse_string would report a damaged file as an error
	return j.data if t != "" and j.parse(t) == OK else null


static func _copy(v: Variant) -> Variant:
	return v.duplicate(true) if v is Dictionary or v is Array else v


func has(path: String) -> bool:
	return data(path) != null


## The same question without reading the file, for what is not open yet
func there(path: String) -> bool:
	return _now[path] != null if _now.has(path) else ModFiles.outside(path) != "" or FileAccess.file_exists(path)


func at(path: String, keys: Array, otherwise = null) -> Variant:
	var v = data(path)
	for k in keys:
		if v is Dictionary and v.has(k):
			v = v[k]
		elif v is Array and k is int and k >= 0 and k < v.size():
			v = v[k]
		else:
			return otherwise
	return v


func own_at(path: String, keys: Array, otherwise = null) -> Variant:
	var v = own(path)
	for k in keys:
		if v is Dictionary and v.has(k):
			v = v[k]
		elif v is Array and k is int and k >= 0 and k < v.size():
			v = v[k]
		else:
			return otherwise
	return v


## Changes made between begin() and commit() are one step for undo.
func begin(label: String) -> void:
	_depth += 1
	if _depth == 1:
		_step = {"label": label, "sets": []}


func commit() -> void:
	_depth -= 1
	if _depth > 0:
		return
	var s := _step
	_step = {}
	if s.sets.is_empty():
		return
	_id += 1
	s.id = _id
	_undo.append(s)
	if _undo.size() > STEPS:
		_dropped = _undo.pop_front().id
	_redo.clear()
	changed.emit(_paths(s))
	state.emit()


static func _paths(s: Dictionary) -> Array:
	var out := {}
	for e in s.sets:
		out[e[0]] = true
	return out.keys()


## As JSON.parse_string would bring it: every number a float. Without that 5 and 5.0 would count as different.
static func as_json(v: Variant) -> Variant:
	if v is int:
		return float(v)
	if v is Array:
		return v.map(as_json)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[str(k)] = as_json(v[k])
		return out
	return v


## `keys` [] = the whole file
func put(path: String, keys: Array, value: Variant) -> void:
	value = as_json(value)
	var was = at(path, keys, GONE)
	if keys.is_empty() and was == null:
		was = GONE
	if is_same(was, value) or (not is_same(was, GONE) and not is_same(value, GONE) and typeof(was) == typeof(value) and was == value):
		return
	var alone := _depth == 0
	if alone:
		begin("")
	_step.sets.append([path, keys.duplicate(), _copy(was), value])
	_place(path, keys, value)
	if alone:
		commit()


func _place(path: String, keys: Array, value: Variant) -> void:
	if not _touched.has(path):
		_wrote[path] = text_of(path)
	_touched[path] = true
	if keys.is_empty():
		_now[path] = null if is_same(value, GONE) else _copy(value)
		return
	var v = data(path)
	if v == null:
		v = {}
		_now[path] = v
	for k in keys.slice(0, -1):
		if v is Dictionary and not v.has(k):
			v[k] = {}
		v = v[k]
	if is_same(value, GONE):
		v.erase(keys[-1])
	else:
		v[keys[-1]] = _copy(value)


func _go(from: Array[Dictionary], to: Array[Dictionary], side: int) -> String:
	if from.is_empty() or _depth > 0:
		return ""
	var s: Dictionary = from.pop_back()
	var list: Array = s.sets.duplicate()
	if side == 2:
		list.reverse()
	for e in list:
		_place(e[0], e[1], e[side])
	to.append(s)
	changed.emit(_paths(s))
	state.emit()
	return s.label


func undo() -> String:
	return _go(_undo, _redo, 2)


func redo() -> String:
	return _go(_redo, _undo, 3)


func can_undo() -> bool:
	return not _undo.is_empty()


func can_redo() -> bool:
	return not _redo.is_empty()


func unsaved() -> bool:
	return _last() != _saved or not _lost.is_empty()


## The number of the step that was done last
func _last() -> int:
	return _undo[-1].id if not _undo.is_empty() else _dropped


## Is there anything of this mod in `path`? A file that nobody touched is not read for that: it is there because
## something is different.
func is_mine(path: String) -> bool:
	return not _alike(path, data(path), _own[path]) if _touched.has(path) else _files.has(path)


static func _same(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b


## Two maps are also the same if they look for their pictures in other folders.
static func _alike(path: String, a: Variant, b: Variant) -> bool:
	if ModFiles.is_map(path) and a is Dictionary and b is Dictionary and a.get("tilesets") is Array and b.get("tilesets") is Array:
		return ModFiles._bare(a) == ModFiles._bare(b)
	return _same(a, b)


# ------------------------------------------------------------------ files
func file_of(path: String) -> String:
	if path == MOD:
		return folder.path_join(MOD)
	for d in ModFiles.DIRS:
		if path.begins_with(d[0]):
			return folder.path_join(d[1] + path.trim_prefix(d[0]))
	return ""


## What has to stand in the file, "" = no file: nothing differs from the built-in one
func text_of(path: String) -> String:
	var now = data(path)
	var mine = _own[path]
	if now == null or _alike(path, now, mine):
		return ""
	if ModFiles.is_map(path):
		return JSON.stringify(_for_tiled(path, _whole(now)), "", false)
	if mine is Dictionary and now is Dictionary:
		var d := differences(now, mine)
		return JSON.stringify(_whole(d), " ", false) if not d.is_empty() else ""
	return JSON.stringify(_whole(now), " ", false)


## `map` with its pictures where Tiled finds them: in the folder tiled/ of the program, beside mods/
## (scripts/make_release.py)
func _for_tiled(path: String, map: Dictionary) -> Dictionary:
	var up := "../".repeat(file_of(path).trim_prefix(folder).count("/") + 1)
	for s in map.get("tilesets", []):
		if s is Dictionary and s.get("source") is String:
			s.source = "%stiled/%s.tsx" % [up, s.source.get_file().get_basename()]
	return map


## Table in table what `now` has otherwise than `was`. null = taken away, a list counts as a whole: as ModFiles
## reads it.
static func differences(now: Dictionary, was: Dictionary) -> Dictionary:
	var out := {}
	for k in now:
		if not was.has(k):
			out[k] = now[k]
		elif now[k] is Dictionary and was[k] is Dictionary:
			var d := differences(now[k], was[k])
			if not d.is_empty():
				out[k] = d
		elif not _same(now[k], was[k]):
			out[k] = now[k]
	for k in was:
		if not now.has(k):
			out[k] = null
	return out


## JSON brings every number as a float; 5 should not become 5.0 in the file.
static func _whole(v: Variant) -> Variant:
	if v is float and v == floorf(v) and absf(v) < 9.0e15:
		return int(v)
	if v is Array:
		return v.map(_whole)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = _whole(v[k])
		return out
	return v


## The files that are open here and that somebody else has written since. Those with a change of ours that is not
## saved do not count.
func changed_outside() -> Array:
	var out := []
	if _depth > 0:
		return out
	for path: String in _disk:
		var file := file_of(path)
		var now := _stamp(file)
		if now == _disk[path][0]:
			continue
		if ModFiles.read(file) == _disk[path][1]:
			_disk[path][0] = now
		elif not _changed_here(path):
			out.append(path)
	return out


func _changed_here(path: String) -> bool:
	return _touched.has(path) and text_of(path) != _wrote.get(path, "")


## Reads the files of changed_outside() again: one step for undo, which needs no saving. A damaged one is not taken
## over: what is open here is all that is left of it, so it has to be saved, unless somebody puts the file right.
func take_over() -> void:
	var paths := changed_outside()
	if paths.is_empty():
		return
	var saved := _last() == _saved
	var names: PackedStringArray = []
	begin("Changed outside")
	for path: String in paths:
		data(path)                             # as it was: it may have been let go
		var v = _read(path)
		if damaged.has(path):
			_news.append("%s was changed outside, but it is damaged (%s) and not taken over. Saving writes it anew." % [path.get_file(), damaged[path]])
			_lost[path] = true
			continue
		_lost.erase(path)
		if not _alike(path, v, _now[path]):
			put(path, [], v if v != null else GONE)
			names.append(path.get_file())
		_wrote[path] = text_of(path)
	if not names.is_empty():
		_news.append("Changed outside and taken over: %s." % ", ".join(names))
		_saved = _id + 1 if saved else -1      # the number that commit() gives to this step
	commit()
	state.emit()


## "" = everything is on the disk, else what could not be written. Only what was changed here since the last time is
## written. Where the file is damaged, or not the one that was read, it is kept under a name of its own.
func save() -> String:
	take_over()
	var done := false
	var faults: PackedStringArray = []
	for path: String in _touched.merged(_lost):
		var t := text_of(path)
		if t == _wrote.get(path, "") and not _lost.has(path):
			continue
		var file := file_of(path)
		var there := ModFiles.read(file)
		var fault := ""
		if t != there:
			var why := "outside" if there != _disk[path][1] else ("damaged" if damaged.has(path) else "")
			if why != "" and FileAccess.file_exists(file):
				var kept := _keep(file, why)
				if kept == "":
					fault = "%s could not be kept, so it is not written over." % file
				else:
					_news.append("%s is kept as %s." % ["What was changed outside" if why == "outside" else "The damaged file", kept.get_file()])
			if fault == "" and not write(file, t):
				fault = "%s could not be written." % file
		if fault != "":
			faults.append(fault)
			continue
		done = true
		_wrote[path] = t
		_disk[path] = [_stamp(file), t]
		damaged.erase(path)
		_lost.erase(path)
	if faults.is_empty():
		_saved = _last()
	elif done:                                 # some of it is there: no step is all that is on the disk
		_saved = -1
	state.emit()
	return " ".join(faults)


## A copy of the file as file.damaged, file.damaged2 ... under the first name that is free. Returns its name, "" = it
## could not be made.
static func _keep(file: String, why: String) -> String:
	var text := FileAccess.get_file_as_bytes(file)
	var out := "%s.%s" % [file, why]
	var n := 1
	while FileAccess.file_exists(out):
		if FileAccess.get_file_as_bytes(out) == text:
			return out
		n += 1
		out = "%s.%s%d" % [file, why, n]
	return out if DirAccess.copy_absolute(file, out) == OK and FileAccess.get_file_as_bytes(out) == text else ""


## What became of files since the last time that this was asked, "" = nothing to tell
func news() -> String:
	var out := " ".join(_news)
	_news.clear()
	return out


## The new text goes into a file of its own first and then takes the place of the old one, which is kept as
## .bak. "" = the file goes away (it is the .bak then).
static func write(file: String, t: String) -> bool:
	DirAccess.make_dir_recursive_absolute(file.get_base_dir())
	if t != "":
		var f := FileAccess.open(file + ".tmp", FileAccess.WRITE)
		if f == null:
			return false
		var ok := f.store_string(t)
		f.close()
		if not ok or FileAccess.get_file_as_string(file + ".tmp") != t:
			DirAccess.remove_absolute(file + ".tmp")
			return false
	if FileAccess.file_exists(file + ".bak"):  # one that is read-only cannot be replaced
		FileAccess.set_read_only_attribute(file + ".bak", false)
	var had := FileAccess.file_exists(file)
	if had and DirAccess.rename_absolute(file, file + ".bak") != OK:
		DirAccess.remove_absolute(file + ".tmp")
		return false
	if t == "" or DirAccess.rename_absolute(file + ".tmp", file) == OK:
		return true
	DirAccess.remove_absolute(file + ".tmp")
	if had:
		DirAccess.rename_absolute(file + ".bak", file)
	return false
