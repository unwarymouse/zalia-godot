class_name ModLoader
extends ResourceFormatLoader
## load("res://assets/...") for the pictures and sounds that ModFiles found next to the program. The same
## settings as the project's import: transparent borders filled, sounds without a loop (the game sets it).

const TYPES := {"png": "ImageTexture", "ogg": "AudioStreamOggVorbis", "wav": "AudioStreamWAV"}


func _get_recognized_extensions() -> PackedStringArray:
	return PackedStringArray(TYPES.keys())


func _handles_type(type: StringName) -> bool:
	return type == &"" or TYPES.values().any(func(t: String) -> bool: return ClassDB.is_parent_class(t, type))


func _recognize_path(path: String, _type: StringName) -> bool:
	return ModFiles.asset(path) != ""


func _exists(path: String) -> bool:
	return ModFiles.asset(path) != ""


func _get_resource_type(path: String) -> String:
	return TYPES.get(path.get_extension().to_lower(), "")


func _load(path: String, _original: String, _threads: bool, _cache: int) -> Variant:
	var r := read(ModFiles.asset(path))
	if r == null:
		ModFiles.drop_asset(path)
		return ERR_FILE_CORRUPT                # the engine goes on to its own loader
	ModFiles.say("%s is used" % ModFiles.asset(path))
	return r


static func read(file: String) -> Resource:
	match file.get_extension().to_lower():
		"png":
			var img := picture(file)
			return ImageTexture.create_from_image(img) if img != null else null
		"ogg":
			var ogg := AudioStreamOggVorbis.load_from_file(file)
			return ogg if ogg != null and ogg.get_length() > 0.0 else null
		"wav":
			var wav := AudioStreamWAV.load_from_file(file)
			return wav if wav != null and wav.get_length() > 0.0 else null
	return null


static func picture(file: String) -> Image:
	var img := Image.load_from_file(file)
	if img == null or img.is_empty():
		return null
	img.convert(Image.FORMAT_RGBA8)
	img.fix_alpha_edges()
	return img
