extends Node
## The first service: it finds the files next to the program before anything else is loaded.


func _init() -> void:
	ModFiles.boot()
